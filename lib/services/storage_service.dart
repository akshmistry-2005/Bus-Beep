import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/ticket.dart';
import '../models/pass.dart';
import '../models/trip_history.dart';
import '../models/app_notification.dart';
import '../data/mock_history_seed.dart';

class StorageService {
  static const String keyOnboardingComplete = 'vbb_onboarding_complete';
  static const String keyUserProfile = 'vbb_user_profile';
  static const String keyTickets = 'vbb_tickets';
  static const String keyPasses = 'vbb_passes';
  static const String keyTripHistory = 'vbb_trip_history';
  static const String keyNotifications = 'vbb_notifications';
  static const String keyRecentSearches = 'vbb_recent_searches';
  static const String keyTrackedBus = 'vbb_tracked_bus';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  bool get isOnboardingComplete => _prefs.getBool(keyOnboardingComplete) ?? false;
  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(keyOnboardingComplete, value);
  }

  // User Profile
  UserProfile getUserProfile() {
    final str = _prefs.getString(keyUserProfile);
    if (str == null) return UserProfile();
    try {
      return UserProfile.fromJson(jsonDecode(str) as Map<String, dynamic>);
    } catch (_) {
      return UserProfile();
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(keyUserProfile, jsonEncode(profile.toJson()));
  }

  // Tickets
  List<Ticket> getTickets() {
    final strList = _prefs.getStringList(keyTickets);
    if (strList == null) {
      final initial = MockHistorySeed.generateInitialTickets();
      saveTickets(initial);
      return initial;
    }
    return strList
        .map((s) => Ticket.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTickets(List<Ticket> tickets) async {
    final list = tickets.map((t) => jsonEncode(t.toJson())).toList();
    await _prefs.setStringList(keyTickets, list);
  }

  // Passes
  List<BusPass> getPasses() {
    final strList = _prefs.getStringList(keyPasses);
    if (strList == null) {
      final initial = MockHistorySeed.generateInitialPasses();
      savePasses(initial);
      return initial;
    }
    return strList
        .map((s) => BusPass.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePasses(List<BusPass> passes) async {
    final list = passes.map((p) => jsonEncode(p.toJson())).toList();
    await _prefs.setStringList(keyPasses, list);
  }

  // Trip History
  List<TripHistoryItem> getTripHistory() {
    final strList = _prefs.getStringList(keyTripHistory);
    if (strList == null) {
      final initial = MockHistorySeed.generateInitialTrips();
      saveTripHistory(initial);
      return initial;
    }
    return strList
        .map((s) => TripHistoryItem.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTripHistory(List<TripHistoryItem> history) async {
    final list = history.map((h) => jsonEncode(h.toJson())).toList();
    await _prefs.setStringList(keyTripHistory, list);
  }

  // Notifications
  List<AppNotification> getNotifications() {
    final strList = _prefs.getStringList(keyNotifications);
    if (strList == null) {
      final initial = MockHistorySeed.generateInitialNotifications();
      saveNotifications(initial);
      return initial;
    }
    return strList
        .map((s) => AppNotification.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveNotifications(List<AppNotification> notifs) async {
    final list = notifs.map((n) => jsonEncode(n.toJson())).toList();
    await _prefs.setStringList(keyNotifications, list);
  }

  // Recent Searches
  List<Map<String, String>> getRecentSearches() {
    final strList = _prefs.getStringList(keyRecentSearches);
    if (strList == null) {
      return [
        {'fromId': 'manjalpur', 'toId': 'railway_station', 'fromName': 'Manjalpur', 'toName': 'Vadodara Railway Station'},
        {'fromId': 'akota', 'toId': 'sayajigunj', 'fromName': 'Akota', 'toName': 'Sayajigunj (ST Depot)'},
        {'fromId': 'gotri', 'toId': 'alkapuri', 'fromName': 'Gotri', 'toName': 'Alkapuri'},
      ];
    }
    return strList
        .map((s) => Map<String, String>.from(jsonDecode(s) as Map))
        .toList();
  }

  Future<void> saveRecentSearches(List<Map<String, String>> searches) async {
    final list = searches.map((s) => jsonEncode(s)).toList();
    await _prefs.setStringList(keyRecentSearches, list);
  }

  // Reset all app data (re-seeds starter data)
  Future<void> resetAllData() async {
    await _prefs.clear();
    await setOnboardingComplete(true);
    await saveUserProfile(UserProfile());
    await saveTickets(MockHistorySeed.generateInitialTickets());
    await savePasses(MockHistorySeed.generateInitialPasses());
    await saveTripHistory(MockHistorySeed.generateInitialTrips());
    await saveNotifications(MockHistorySeed.generateInitialNotifications());
  }
}
