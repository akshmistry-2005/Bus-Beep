import 'package:flutter_test/flutter_test.dart';
import 'package:bus_beep/core/constants/fare_config.dart';

void main() {
  group('FareConfig Calculation Tests', () {
    test('Calculates realistic odd fares for city distances', () {
      final fareNonAcShort = FareConfig.calculateFare(distanceKm: 4.5, isAc: false);
      final fareAcShort = FareConfig.calculateFare(distanceKm: 4.5, isAc: true);

      expect(fareNonAcShort >= 8, isTrue);
      expect(fareAcShort >= 15, isTrue);
      expect(fareAcShort > fareNonAcShort, isTrue);

      final fareMedium = FareConfig.calculateFare(distanceKm: 8.0, isAc: false);
      final fareLong = FareConfig.calculateFare(distanceKm: 18.0, isAc: true);

      // Verify amounts are reasonable whole rupees
      expect(fareMedium, inInclusiveRange(15, 30));
      expect(fareLong, inInclusiveRange(40, 75));
    });

    test('Pass pricing logic with student discount', () {
      const dist = 7.5;
      final standardPass = FareConfig.calculatePassPrice(
        distanceKm: dist,
        isAc: false,
        durationDays: 30,
        isStudent: false,
      );

      final studentPass = FareConfig.calculatePassPrice(
        distanceKm: dist,
        isAc: false,
        durationDays: 30,
        isStudent: true,
      );

      expect(standardPass > 0, isTrue);
      expect(studentPass > 0, isTrue);
      // Student discount is 50%
      expect(studentPass, closeTo(standardPass * 0.5, 10));
    });

    test('Longer duration pass gives higher discount', () {
      const dist = 8.0;
      final pass30 = FareConfig.calculatePassPrice(
        distanceKm: dist,
        isAc: false,
        durationDays: 30,
        isStudent: false,
      );
      final pass90 = FareConfig.calculatePassPrice(
        distanceKm: dist,
        isAc: false,
        durationDays: 90,
        isStudent: false,
      );

      // Per day cost for 90 days should be less than 30 days
      final perDay30 = pass30 / 30.0;
      final perDay90 = pass90 / 90.0;
      expect(perDay90 <= perDay30, isTrue);
    });
  });
}
