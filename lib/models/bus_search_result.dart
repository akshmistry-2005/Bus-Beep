import 'bus.dart';
import 'bus_line.dart';
import 'bus_stop.dart';

class BusSearchResult {
  final Bus bus;
  final BusLine line;
  final BusStop boardingStop;
  final BusStop destinationStop;
  final int direction;
  final int etaMinutes;
  final DateTime expectedArrivalTime;
  final int travelDurationMinutes;
  final int fare;
  final int stopsCount;
  final int delayMinutes;
  final String statusText;
  final bool isAtBoardingStop;
  final bool hasDepartedBoardingStop;

  BusSearchResult({
    required this.bus,
    required this.line,
    required this.boardingStop,
    required this.destinationStop,
    required this.direction,
    required this.etaMinutes,
    required this.expectedArrivalTime,
    required this.travelDurationMinutes,
    required this.fare,
    required this.stopsCount,
    required this.delayMinutes,
    required this.statusText,
    this.isAtBoardingStop = false,
    this.hasDepartedBoardingStop = false,
  });

  String get routeNumber => line.routeNumber;
  String get destinationBoard => line.destinationBoardText(direction);
  String get plateNumber => bus.plateNumber;
  bool get isAc => bus.type.isAc;
  int get freeSeats => bus.freeSeatsCount;
  String get crowdLabel => bus.crowdLabel;
}

class BusLiveTrackingState {
  final Bus bus;
  final BusLine line;
  final int direction;
  final double currentLat;
  final double currentLng;
  final double heading;
  final int etaToUserStopMinutes;
  final String statusBannerText;
  final String currentOrNextStopName;
  final int passedStopsCount;
  final int totalStopsCount;
  final double traveledPolylineRatio; // 0.0 to 1.0
  final bool isAtUserStop;
  final bool hasPassedUserStop;
  final bool isTripCompleted;
  final List<BusStop> stops;

  BusLiveTrackingState({
    required this.bus,
    required this.line,
    required this.direction,
    required this.currentLat,
    required this.currentLng,
    required this.heading,
    required this.etaToUserStopMinutes,
    required this.statusBannerText,
    required this.currentOrNextStopName,
    required this.passedStopsCount,
    required this.totalStopsCount,
    required this.traveledPolylineRatio,
    required this.isAtUserStop,
    required this.hasPassedUserStop,
    required this.isTripCompleted,
    required this.stops,
  });
}
