import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/pulse_dot.dart';

class NearbyStopsCard extends StatelessWidget {
  final VoidCallback onOpenMap;

  const NearbyStopsCard({
    super.key,
    required this.onOpenMap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.near_me_rounded, size: 18, color: AppColors.accentTomato),
                  SizedBox(width: 8),
                  Text(
                    'Nearby Stops',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onOpenMap,
                child: const Text(
                  'Live Radar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentTomato,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildStopRow(
            stopName: 'Manjalpur Bus Stand',
            routes: ['27', '27A', '5', '45B'],
            nextArrival: '2 min',
            isNextAc: true,
          ),
          const Divider(height: 16, color: AppColors.borderLight),
          _buildStopRow(
            stopName: 'Darbar Chowkdi Stop',
            routes: ['1', '9', '17'],
            nextArrival: '6 min',
            isNextAc: false,
          ),
        ],
      ),
    );
  }

  Widget _buildStopRow({
    required String stopName,
    required List<String> routes,
    required String nextArrival,
    required bool isNextAc,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.directions_bus_rounded, size: 18, color: AppColors.textPrimary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stopName,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: routes.map((r) {
                  return Container(
                    margin: const EdgeInsets.only(right: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      r,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                const PulseDot(size: 5, color: AppColors.successGreen),
                const SizedBox(width: 4),
                Text(
                  nextArrival,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
            Text(
              isNextAc ? 'AC Electric' : 'CNG Bus',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
