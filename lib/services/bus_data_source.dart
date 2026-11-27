import '../models/bus.dart';
import '../models/bus_line.dart';
import '../models/bus_search_result.dart';

abstract class IBusDataSource {
  void initialize();
  void dispose();

  Stream<DateTime> get tickStream;

  List<BusSearchResult> searchBuses({
    required String fromDestinationId,
    required String toDestinationId,
    DateTime? departureTime,
    bool alwaysOn = true,
  });

  BusLiveTrackingState getLiveTrackingState({
    required String busId,
    required String boardingDestinationId,
    required String destinationId,
    DateTime? currentTime,
  });

  Bus? getBusById(String busId);
  BusLine? getLineById(String lineId);
  BusLine? getLineByRouteNumber(String routeNumber);
}
