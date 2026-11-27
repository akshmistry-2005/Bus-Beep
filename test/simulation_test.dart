import 'package:flutter_test/flutter_test.dart';
import 'package:bus_beep/data/fleet_data.dart';
import 'package:bus_beep/data/routes_data.dart';
import 'package:bus_beep/models/bus.dart';
import 'package:bus_beep/models/seat.dart';
import 'package:bus_beep/services/simulation_engine.dart';

void main() {
  group('Fleet & Routes Data Tests', () {
    test('Fleet has at least 120 authentic buses with Vadodara GJ-06 plates', () {
      expect(vadodaraFleet.length >= 120, isTrue);
      for (final bus in vadodaraFleet) {
        expect(bus.plateNumber.startsWith('GJ-06-'), isTrue);
        expect(bus.driverName.isNotEmpty, isTrue);
        expect(bus.conductorName.isNotEmpty, isTrue);
      }
    });

    test('Network has at least 35 numbered routes', () {
      expect(vadodaraBusLines.length >= 35, isTrue);
      for (final line in vadodaraBusLines) {
        expect(line.stopsA.isNotEmpty, isTrue);
        expect(line.stopsB.isNotEmpty, isTrue);
        expect(line.polylineA.isNotEmpty, isTrue);
      }
    });

    test('Bus seat layouts and categories', () {
      final acSeats = createSeatsForType(BusType.acElectric);
      final nonAcSeats = createSeatsForType(BusType.cngNonAc);

      expect(acSeats.length, equals(28));
      expect(nonAcSeats.length, equals(32));

      // Row 1 accessible
      expect(acSeats.any((s) => s.category == SeatCategory.accessible), isTrue);
      // Rows 2 & 3 women
      expect(acSeats.any((s) => s.category == SeatCategory.women), isTrue);
      // General
      expect(acSeats.any((s) => s.category == SeatCategory.general), isTrue);
    });
  });

  group('Simulation Engine State & Always-On Tests', () {
    test('Live tracking state computes valid coordinates and banner text', () {
      final engine = SimulationEngine()..initialize();
      final bus = vadodaraFleet.first;

      final state = engine.getLiveTrackingState(
        busId: bus.id,
        boardingDestinationId: 'manjalpur',
        destinationId: 'railway_station',
      );

      expect(state.currentLat, inInclusiveRange(22.20, 22.50));
      expect(state.currentLng, inInclusiveRange(73.05, 73.40));
      expect(state.statusBannerText.isNotEmpty, isTrue);
      expect(state.stops.isNotEmpty, isTrue);
    });

    test('Always-on toggle behavior', () {
      final engine = SimulationEngine()..initialize();
      final midnightTime = DateTime(2026, 11, 23, 2, 30); // 2:30 AM

      // When alwaysOn = false at 2:30 AM, should return 0 buses (service closed)
      final nightClosed = engine.searchBuses(
        fromDestinationId: 'manjalpur',
        toDestinationId: 'railway_station',
        departureTime: midnightTime,
        alwaysOn: false,
      );
      expect(nightClosed.isEmpty, isTrue);

      // When alwaysOn = true at 2:30 AM, should return live buses
      final nightAlwaysOn = engine.searchBuses(
        fromDestinationId: 'manjalpur',
        toDestinationId: 'railway_station',
        departureTime: midnightTime,
        alwaysOn: true,
      );
      expect(nightAlwaysOn.length >= 5, isTrue);
    });
  });
}
