import 'package:flutter/material.dart';

class AppColors {
  // Main Canvas
  static const Color background = Color(0xFFFFF7E6); // Warm cream
  static const Color surface = Color(0xFFFFFFFF); // Card white
  static const Color surfaceSubtle = Color(0xFFF9F1E2); // Off-cream for containers

  // Primary & Accents (Solid only, NO gradients)
  static const Color primaryYellow = Color(0xFFFFCC33); // Sunshine yellow
  static const Color primaryDark = Color(0xFFE5B320);
  static const Color accentTomato = Color(0xFFE8603C); // Soft terracotta / alert
  static const Color secondaryOrange = Color(0xFFFF9800);

  // Text colors
  static const Color textPrimary = Color(0xFF2B2118); // Deep warm brown-black
  static const Color textSecondary = Color(0xFF8A7F73); // Warm grey
  static const Color textMuted = Color(0xFFB5A99B);
  static const Color borderLight = Color(0xFFEDE3D2);

  // Status & Indicators
  static const Color successGreen = Color(0xFF7BC67E); // Fresh soft green
  static const Color infoBlue = Color(0xFF8EC5E8); // Calm sky blue

  // Seat Colors
  static const Color seatFree = Color(0xFF7BC67E); // Fresh soft green
  static const Color seatOccupied = Color(0xFFCFC3B5); // Warm taupe
  static const Color seatOccupiedDark = Color(0xFF9E9284);
  static const Color seatWomen = Color(0xFFF4A6B8); // Soft rose
  static const Color seatWomenOccupied = Color(0xFFD37B8E);
  static const Color seatAccessible = Color(0xFF9CC3E6); // Soft lavender-blue
  static const Color seatAccessibleOccupied = Color(0xFF6B9EC8);

  // Travel Calendar Day Colors
  static const Color calendarTicket = Color(0xFF7BC67E); // Soft green (ticket trips)
  static const Color calendarPass = Color(0xFFFFCC33); // Yellow (pass trips)
  static const Color calendarBoth = Color(0xFFFF8A65); // Coral (both ticket + pass)

  // Quick Action Card Colors
  static const Color cardYellow = Color(0xFFFFCC33);
  static const Color cardGreen = Color(0xFFA5D6A7);
  static const Color cardBlue = Color(0xFFB3E5FC);
  static const Color cardPeach = Color(0xFFFFCCBC);
}
