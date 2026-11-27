import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/pulse_dot.dart';
import '../../../data/popular_pairs_data.dart';
import '../../../data/destinations_data.dart';

class PopularRoutesBar extends StatelessWidget {
  final Function(String fromId, String toId, String fromName, String toName) onRouteSelected;

  const PopularRoutesBar({
    super.key,
    required this.onRouteSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Top 8 popular routes for horizontal scroll
    final displayPairs = popularRoutePairs.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Popular Routes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Live ETAs',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.accentTomato,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: displayPairs.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final pair = displayPairs[index];
              final fromDest = findDestinationById(pair.fromDestinationId);
              final toDest = findDestinationById(pair.toDestinationId);

              // Pseudo natural ETA for quick preview chip: 3 to 9 min
              final nextInMinutes = 3 + (index * 2 + 1) % 7;

              return GestureDetector(
                onTap: () {
                  if (fromDest != null && toDest != null) {
                    onRouteSelected(fromDest.id, toDest.id, fromDest.name, toDest.name);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLight, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            pair.label,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const PulseDot(size: 5, color: AppColors.successGreen),
                              const SizedBox(width: 4),
                              Text(
                                'Next bus in $nextInMinutes min',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
