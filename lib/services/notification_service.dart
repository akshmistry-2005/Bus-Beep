import 'dart:async';
import '../models/app_notification.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final StreamController<AppNotification> _inAppNotificationStream =
      StreamController<AppNotification>.broadcast();
  Stream<AppNotification> get inAppNotificationStream =>
      _inAppNotificationStream.stream;

  // Track active alerts set for buses
  final Map<String, int> _busAlertMinutes = {}; // busId -> alertTimingMinutes
  final Set<String> _firedAlerts = {};

  void setBusArrivalAlert(String busId, int alertTimingMinutes) {
    _busAlertMinutes[busId] = alertTimingMinutes;
    _firedAlerts.remove(busId);
  }

  void removeBusArrivalAlert(String busId) {
    _busAlertMinutes.remove(busId);
    _firedAlerts.remove(busId);
  }

  bool hasAlertForBus(String busId) => _busAlertMinutes.containsKey(busId);

  void checkAndTriggerAlert({
    required String busId,
    required String busPlate,
    required String routeNumber,
    required String stopName,
    required int etaMinutes,
    required bool isOnBusDetailScreen,
  }) {
    if (!_busAlertMinutes.containsKey(busId)) return;
    if (_firedAlerts.contains(busId)) return;

    final targetAlertTime = _busAlertMinutes[busId] ?? 0;

    if (etaMinutes <= targetAlertTime) {
      _firedAlerts.add(busId);
      final title = etaMinutes == 0
          ? 'Bus $routeNumber has arrived! 🎉'
          : 'Bus $routeNumber arriving in $etaMinutes min';
      final body = 'Bus $busPlate on Route $routeNumber is now at $stopName.';

      final notif = AppNotification(
        id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        timestamp: DateTime.now(),
        type: etaMinutes == 0 ? NotificationType.busArrived : NotificationType.busApproaching,
      );

      _inAppNotificationStream.add(notif);
    }
  }

  void postNotification(AppNotification notif) {
    _inAppNotificationStream.add(notif);
  }

  void dispose() {
    _inAppNotificationStream.close();
  }
}
