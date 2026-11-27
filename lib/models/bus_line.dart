import 'package:latlong2/latlong.dart';
import 'bus_stop.dart';

class BusLine {
  final String id;
  final String routeNumber;
  final int colorValue; // e.g. 0xFFE8603C
  final String terminalA;
  final String terminalB;
  final String viaText;
  final List<BusStop> stopsA;
  final List<BusStop> stopsB;
  final List<LatLng> polylineA;
  final List<LatLng> polylineB;
  final int peakFrequencyMinutes;
  final int middayFrequencyMinutes;
  final int nightFrequencyMinutes;
  final int firstTripMinutes; // minutes from midnight (e.g. 345 for 5:45 AM)
  final int lastTripMinutes; // minutes from midnight (e.g. 1380 for 11:00 PM)
  final double distanceKm;

  const BusLine({
    required this.id,
    required this.routeNumber,
    required this.colorValue,
    required this.terminalA,
    required this.terminalB,
    required this.viaText,
    required this.stopsA,
    required this.stopsB,
    required this.polylineA,
    required this.polylineB,
    required this.peakFrequencyMinutes,
    required this.middayFrequencyMinutes,
    required this.nightFrequencyMinutes,
    required this.firstTripMinutes,
    required this.lastTripMinutes,
    required this.distanceKm,
  });

  String get displayName => '$terminalA ↔ $terminalB';
  String destinationBoardText(int direction) {
    if (direction == 0) {
      return '$terminalB $viaText';
    } else {
      return '$terminalA $viaText';
    }
  }

  List<BusStop> getStops(int direction) => direction == 0 ? stopsA : stopsB;
  List<LatLng> getPolyline(int direction) => direction == 0 ? polylineA : polylineB;

  int? findStopIndexByDestinationId(String destinationId, int direction) {
    final list = getStops(direction);
    for (int i = 0; i < list.length; i++) {
      if (list[i].destinationId == destinationId) return i;
    }
    return null;
  }
}
