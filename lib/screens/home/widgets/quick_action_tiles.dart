import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/cartoon_bus.dart';

class QuickActionTiles extends StatelessWidget {
  final VoidCallback onTrackBus;
  final VoidCallback onApplyPass;
  final VoidCallback onMyTickets;
  final VoidCallback onPlanTrip;

  const QuickActionTiles({
    super.key,
    required this.onTrackBus,
    required this.onApplyPass,
    required this.onMyTickets,
    required this.onPlanTrip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Row 1: Plan Trip (white tile) + Track a Bus (large yellow tile with bleeding bus)
        Row(
          children: [
            // Plan a Trip (White tile with pin icon)
            Expanded(
              flex: 4,
              child: _buildWhiteTile(
                title: 'New Trip',
                subtitle: 'Find buses',
                icon: Icons.location_on_rounded,
                iconColor: AppColors.accentTomato,
                onTap: onPlanTrip,
              ),
            ),
            const SizedBox(width: 14),
            // Track a Bus (Yellow feature tile with cartoon bus bleeding off right edge)
            Expanded(
              flex: 6,
              child: _buildFeatureTile(
                title: 'Track Bus',
                subtitle: 'Live bus radar',
                backgroundColor: AppColors.primaryYellow,
                textColor: AppColors.textPrimary,
                busColor: const Color(0xFFF9A825),
                stripeColor: const Color(0xFFE65100),
                onTap: onTrackBus,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Row 2: Apply for Pass (Green feature tile) + My Tickets (White tile)
        Row(
          children: [
            // Apply for Pass (Green tile with bus illustration bleeding off)
            Expanded(
              flex: 6,
              child: _buildFeatureTile(
                title: 'Apply Pass',
                subtitle: 'Save up to 50%',
                backgroundColor: const Color(0xFFA5D6A7),
                textColor: const Color(0xFF1B5E20),
                busColor: const Color(0xFF2E7D32),
                stripeColor: const Color(0xFF81C784),
                onTap: onApplyPass,
              ),
            ),
            const SizedBox(width: 14),
            // My Tickets (White tile with ticket icon)
            Expanded(
              flex: 4,
              child: _buildWhiteTile(
                title: 'My Tickets',
                subtitle: 'Pass & rides',
                icon: Icons.confirmation_number_rounded,
                iconColor: const Color(0xFF1E88E5),
                onTap: onMyTickets,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWhiteTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 114,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.borderLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTile({
    required String title,
    required String subtitle,
    required Color backgroundColor,
    required Color textColor,
    required Color busColor,
    required Color stripeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 114,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            // Text on left with dedicated space so bus never overlaps
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: textColor.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            // Bus illustration placed on the right side with space between
            CartoonBusSide(
              width: 78,
              height: 48,
              primaryColor: busColor,
              stripeColor: stripeColor,
            ),
          ],
        ),
      ),
    );
  }
}
