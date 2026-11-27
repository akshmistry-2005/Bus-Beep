import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../models/ticket.dart';
import '../models/pass.dart';
import '../models/trip_history.dart';
import '../models/app_notification.dart';
import '../services/storage_service.dart';
import '../services/simulation_engine.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  final StorageService storage;
  final SimulationEngine simulation;
  final NotificationService notifications = NotificationService();
  final Uuid _uuid = const Uuid();

  late UserProfile profile;
  late List<Ticket> tickets;
  late List<BusPass> passes;
  late List<TripHistoryItem> tripHistory;
  late List<AppNotification> appNotifications;
  late List<Map<String, String>> recentSearches;

  String? activeTrackedBusId;
  String? activeBoardingDestinationId;
  String? activeDestinationId;

  StreamSubscription? _simSubscription;
  StreamSubscription? _notifSubscription;

  AppState({
    required this.storage,
    required this.simulation,
  }) {
    _loadState();
  }

  void _loadState() {
    profile = storage.getUserProfile();
    tickets = storage.getTickets();
    passes = storage.getPasses();
    tripHistory = storage.getTripHistory();
    appNotifications = storage.getNotifications();
    recentSearches = storage.getRecentSearches();

    // Listen to simulation engine ticks
    _simSubscription = simulation.tickStream.listen((now) {
      _onSimulationTick(now);
      notifyListeners();
    });

    // Listen to in-app alerts
    _notifSubscription = notifications.inAppNotificationStream.listen((notif) {
      addNotification(notif);
    });
  }

  void _onSimulationTick(DateTime now) {
    // Check if active tickets should transition to completed
    bool ticketsUpdated = false;
    for (final ticket in tickets) {
      if (ticket.status == TicketStatus.active) {
        // If issued more than 45 minutes ago or bus completed
        final diff = now.difference(ticket.issuedAt).inMinutes;
        if (diff > 40) {
          ticket.status = TicketStatus.completed;
          ticketsUpdated = true;
        }
      }
    }
    if (ticketsUpdated) {
      storage.saveTickets(tickets);
    }

    // Check arrival alerts for tracked buses
    if (activeTrackedBusId != null && activeBoardingDestinationId != null && activeDestinationId != null) {
      final state = simulation.getLiveTrackingState(
        busId: activeTrackedBusId!,
        boardingDestinationId: activeBoardingDestinationId!,
        destinationId: activeDestinationId!,
      );

      notifications.checkAndTriggerAlert(
        busId: activeTrackedBusId!,
        busPlate: state.bus.plateNumber,
        routeNumber: state.line.routeNumber,
        stopName: state.currentOrNextStopName,
        etaMinutes: state.etaToUserStopMinutes,
        isOnBusDetailScreen: false,
      );
    }
  }

  // Active / Upcoming cards for Home tab (Section 5.1 & Reference A)
  List<Ticket> get activeTickets =>
      tickets.where((t) => t.status == TicketStatus.active).toList();

  BusPass? get primaryActivePass {
    for (final p in passes) {
      if (p.status == PassStatus.active && p.isCurrentlyValid) {
        return p;
      }
    }
    return null;
  }

  int get unreadNotificationCount =>
      appNotifications.where((n) => !n.isRead).length;

  void trackBus({
    required String busId,
    required String boardingDestinationId,
    required String destinationId,
  }) {
    activeTrackedBusId = busId;
    activeBoardingDestinationId = boardingDestinationId;
    activeDestinationId = destinationId;
    notifyListeners();
  }

  void untrackBus() {
    activeTrackedBusId = null;
    activeBoardingDestinationId = null;
    activeDestinationId = null;
    notifyListeners();
  }

  // Buy Ticket (Section 5.5 & 5.6)
  Future<Ticket> buyTicket({
    required String fromStop,
    required String toStop,
    required String routeNumber,
    required String lineId,
    required String busPlateNumber,
    required String busId,
    required bool isAc,
    required int passengerCount,
    required int farePaid,
  }) async {
    final now = DateTime.now();
    final randomIdNum = 10000 + (now.millisecondsSinceEpoch % 90000);
    final ticketId = 'VBB-${now.year}-${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$randomIdNum';

    final ticket = Ticket(
      id: ticketId,
      passengerName: profile.name,
      fromStop: fromStop,
      toStop: toStop,
      routeNumber: routeNumber,
      lineId: lineId,
      busPlateNumber: busPlateNumber,
      busId: busId,
      isAc: isAc,
      passengerCount: passengerCount,
      farePaid: farePaid,
      issuedAt: now,
      barcodeData: 'VBB-$randomIdNum',
      qrData: 'VBB-TICKET-$ticketId-$routeNumber-$farePaid',
      status: TicketStatus.active,
    );

    tickets.insert(0, ticket);
    await storage.saveTickets(tickets);

    // Record in Trip History
    final historyItem = TripHistoryItem(
      id: 'trip_${_uuid.v4()}',
      routeNumber: routeNumber,
      lineId: lineId,
      fromStop: fromStop,
      toStop: toStop,
      busPlateNumber: busPlateNumber,
      timestamp: now,
      paymentType: TripPaymentType.ticket,
      farePaid: farePaid,
      isAc: isAc,
    );
    tripHistory.insert(0, historyItem);
    await storage.saveTripHistory(tripHistory);

    // Track this bus
    activeTrackedBusId = busId;

    // Post notification
    final notif = AppNotification(
      id: 'notif_${_uuid.v4()}',
      title: 'Ticket Confirmed! 🎫',
      body: 'Your ticket ($ticketId) for Route $routeNumber is ready. Show to conductor.',
      timestamp: now,
      type: NotificationType.ticketConfirmed,
    );
    addNotification(notif);

    notifyListeners();
    return ticket;
  }

  // Apply Pass (Section 8)
  Future<BusPass> applyPass({
    required String fromDestination,
    required String toDestination,
    required bool isAc,
    required int durationDays,
    required DateTime startDate,
    required bool isStudent,
    String? studentInstitute,
    required int pricePaid,
  }) async {
    final now = DateTime.now();
    final randomPassNum = 10000 + (now.millisecondsSinceEpoch % 90000);
    final passId = 'VBP-${now.year}-$randomPassNum';
    final endDate = startDate.add(Duration(days: durationDays));

    final pass = BusPass(
      id: passId,
      passengerName: profile.name,
      phoneNumber: profile.phone,
      fromDestination: fromDestination,
      toDestination: toDestination,
      isAc: isAc,
      durationDays: durationDays,
      startDate: startDate,
      endDate: endDate,
      isStudent: isStudent,
      studentInstitute: studentInstitute,
      pricePaid: pricePaid,
      qrData: 'VBP-PASS-$passId-$fromDestination-$toDestination',
      status: PassStatus.active,
    );

    passes.insert(0, pass);
    await storage.savePasses(passes);

    // Notification
    final notif = AppNotification(
      id: 'notif_${_uuid.v4()}',
      title: 'Bus Pass Issued 🎉',
      body: '$durationDays-day ${isAc ? "AC" : "Non-AC"} pass for $fromDestination ↔ $toDestination is now active.',
      timestamp: now,
      type: NotificationType.passIssued,
    );
    addNotification(notif);

    notifyListeners();
    return pass;
  }

  // Log a trip using a valid pass (Section 8.4)
  Future<void> logPassTrip({
    required String routeNumber,
    required String lineId,
    required String fromStop,
    required String toStop,
    required String busPlateNumber,
    required bool isAc,
  }) async {
    final now = DateTime.now();
    final historyItem = TripHistoryItem(
      id: 'trip_${_uuid.v4()}',
      routeNumber: routeNumber,
      lineId: lineId,
      fromStop: fromStop,
      toStop: toStop,
      busPlateNumber: busPlateNumber,
      timestamp: now,
      paymentType: TripPaymentType.pass,
      farePaid: 0,
      isAc: isAc,
    );
    tripHistory.insert(0, historyItem);
    await storage.saveTripHistory(tripHistory);

    final notif = AppNotification(
      id: 'notif_${_uuid.v4()}',
      title: 'Pass Ride Logged',
      body: 'Trip logged on Route $routeNumber using your active pass.',
      timestamp: now,
      type: NotificationType.tripCompleted,
    );
    addNotification(notif);

    notifyListeners();
  }

  // Recent searches
  void addRecentSearch({
    required String fromId,
    required String toId,
    required String fromName,
    required String toName,
  }) {
    recentSearches.removeWhere((s) => s['fromId'] == fromId && s['toId'] == toId);
    recentSearches.insert(0, {
      'fromId': fromId,
      'toId': toId,
      'fromName': fromName,
      'toName': toName,
    });
    if (recentSearches.length > 8) {
      recentSearches = recentSearches.sublist(0, 8);
    }
    storage.saveRecentSearches(recentSearches);
    notifyListeners();
  }

  // Notifications
  void addNotification(AppNotification notif) {
    appNotifications.insert(0, notif);
    storage.saveNotifications(appNotifications);
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final index = appNotifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      appNotifications[index].isRead = true;
      storage.saveNotifications(appNotifications);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (final n in appNotifications) {
      n.isRead = true;
    }
    storage.saveNotifications(appNotifications);
    notifyListeners();
  }

  // Profile & Preferences
  void updateProfileNameAndPhone(String name, String phone) {
    profile.name = name;
    profile.phone = phone;
    storage.saveUserProfile(profile);
    notifyListeners();
  }

  void toggleAlwaysOnService(bool enabled) {
    profile.alwaysOnService = enabled;
    storage.saveUserProfile(profile);
    notifyListeners();
  }

  void setAlertTimingMinutes(int minutes) {
    profile.alertTimingMinutes = minutes;
    storage.saveUserProfile(profile);
    notifyListeners();
  }

  void toggleFavoriteRoute(String routeNumber) {
    if (profile.favouriteRouteNumbers.contains(routeNumber)) {
      profile.favouriteRouteNumbers.remove(routeNumber);
    } else {
      profile.favouriteRouteNumbers.add(routeNumber);
    }
    storage.saveUserProfile(profile);
    notifyListeners();
  }

  bool isRouteFavorite(String routeNumber) =>
      profile.favouriteRouteNumbers.contains(routeNumber);

  // Reset all app data (Section 10 & 5.9)
  Future<void> resetAllData() async {
    await storage.resetAllData();
    profile = storage.getUserProfile();
    tickets = storage.getTickets();
    passes = storage.getPasses();
    tripHistory = storage.getTripHistory();
    appNotifications = storage.getNotifications();
    recentSearches = storage.getRecentSearches();
    activeTrackedBusId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _simSubscription?.cancel();
    _notifSubscription?.cancel();
    notifications.dispose();
    super.dispose();
  }
}
