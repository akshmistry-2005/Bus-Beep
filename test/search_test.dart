import 'package:flutter_test/flutter_test.dart';
import 'package:bus_beep/services/simulation_engine.dart';
import 'package:bus_beep/data/destinations_data.dart';
import 'package:bus_beep/data/popular_pairs_data.dart';

void main() {
  late SimulationEngine engine;

  setUpAll(() {
    engine = SimulationEngine();
    engine.initialize();
  });

  group('Destination Data & Autocomplete Tests', () {
    test('Has at least 50 authentic Vadodara destinations', () {
      expect(vadodaraDestinations.length >= 50, isTrue);
    });

    test('Destinations match English, Gujarati and alternate spellings', () {
      final st = findDestinationById('railway_station');
      expect(st, isNotNull);
      expect(st!.matchesQuery('Baroda Railway Station'), isTrue);
      expect(st.matchesQuery('Vadodara Junction'), isTrue);
      expect(st.matchesQuery('BRC'), isTrue);
      expect(st.matchesQuery('વડોદરા'), isTrue);

      final akota = findDestinationById('akota');
      expect(akota, isNotNull);
      expect(akota!.matchesQuery('Akota Garden'), isTrue);
      expect(akota.matchesQuery('અકોટા'), isTrue);
    });
  });

  group('Bus Search & Popular Pairs (Acceptance Checklist 1 & 2)', () {
    test('Search Manjalpur -> Vadodara Railway Station returns >= 5 buses with distinct ETAs', () {
      final results = engine.searchBuses(
        fromDestinationId: 'manjalpur',
        toDestinationId: 'railway_station',
        alwaysOn: true,
      );

      expect(results.length >= 5, isTrue);

      // Verify ETAs are non-negative and sorted
      for (int i = 0; i < results.length; i++) {
        expect(results[i].etaMinutes >= 0, isTrue);
        if (i > 0) {
          expect(results[i].etaMinutes >= results[i - 1].etaMinutes, isTrue);
        }
      }

      // Check ETAs are naturally spaced (not identical steps 5, 10, 15, 20, 25)
      final etas = results.map((r) => r.etaMinutes).toList();
      final diffs = <int>[];
      for (int i = 1; i < etas.length; i++) {
        diffs.add(etas[i] - etas[i - 1]);
      }
      // Diffs should not all be exactly 5
      final allFive = diffs.every((d) => d == 5);
      expect(allFive, isFalse);
    });

    test('Search returns >= 5 buses for at least 20 popular pairs', () {
      final testPairs = popularRoutePairs.take(25).toList();
      int successCount = 0;

      for (final pair in testPairs) {
        final results = engine.searchBuses(
          fromDestinationId: pair.fromDestinationId,
          toDestinationId: pair.toDestinationId,
          alwaysOn: true,
        );

        if (results.length >= 5) {
          successCount++;
        }
      }

      expect(successCount >= 20, isTrue);
    });
  });
}
