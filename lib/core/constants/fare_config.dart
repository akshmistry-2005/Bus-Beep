// Vadodara City Bus Fare Configuration (based on VMC/VTCOS stage tariff)
import 'dart:math';

class FareConfig {
  // Base non-AC fare: ₹7 for first 2 km, then ₹1.8 per km
  static const double baseNonAcFare = 7.0;
  static const double perKmNonAc = 1.8;

  // Base AC Electric fare: ₹12 for first 2 km, then ₹2.8 per km
  static const double baseAcFare = 12.0;
  static const double perKmAc = 2.8;

  // Calculates exact fare in whole rupees for journey distance
  // Produces realistic odd numbers like ₹18, ₹27, ₹37, ₹55
  static int calculateFare({
    required double distanceKm,
    required bool isAc,
  }) {
    final dist = max(1.0, distanceKm);
    double fare;
    if (isAc) {
      fare = baseAcFare + (dist - 1.0) * perKmAc;
    } else {
      fare = baseNonAcFare + (dist - 1.0) * perKmNonAc;
    }
    // Round to whole rupees
    int rounded = fare.round();
    // Ensure minimum fares
    if (isAc && rounded < 15) rounded = 15;
    if (!isAc && rounded < 8) rounded = 8;
    return rounded;
  }

  // Pass pricing logic (Section 8.3)
  // Daily rate = round-trip fare for distance with discount
  // Student concession = 50% extra discount
  static int calculatePassPrice({
    required double distanceKm,
    required bool isAc,
    required int durationDays, // 30, 45, 60, 90
    required bool isStudent,
  }) {
    final singleFare = calculateFare(distanceKm: distanceKm, isAc: isAc);
    final dailyRoundTrip = singleFare * 2;

    // Discount percentage based on duration
    double passDiscountFactor;
    switch (durationDays) {
      case 30:
        passDiscountFactor = 0.80; // 20% discount on regular days
        break;
      case 45:
        passDiscountFactor = 0.75; // 25% discount
        break;
      case 60:
        passDiscountFactor = 0.70; // 30% discount
        break;
      case 90:
        passDiscountFactor = 0.65; // 35% discount
        break;
      default:
        passDiscountFactor = 0.80;
    }

    // Assume 24 travel days per month of pass validity
    final effectiveDays = (durationDays * 0.80).round();
    double total = dailyRoundTrip * effectiveDays * passDiscountFactor;

    if (isStudent) {
      total = total * 0.50; // 50% student discount
    }

    return (total / 10).round() * 10; // Clean rounded pass amount
  }
}
