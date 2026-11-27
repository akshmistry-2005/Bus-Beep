import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../models/bus_stop.dart';

class StopsTimelineView extends StatelessWidget {
  final List<BusStop> stops;
  final int currentStopIndex;
  final String boardingDestinationId;
  final String destinationId;
  final DateTime startTime;

  const StopsTimelineView({
    super.key,
    required this.stops,
    required this.currentStopIndex,
    required this.boardingDestinationId,
    required this.destinationId,
    required this.startTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              const Text(
                'Route Stops & Timetable',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${stops.length} stops',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Vertical timeline list
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stops.length,
            itemBuilder: (context, index) {
              final stop = stops[index];
              final isPassed = index < currentStopIndex;
              final isCurrent = index == currentStopIndex;
              final isBoarding = stop.destinationId == boardingDestinationId;
              final isDestination = stop.destinationId == destinationId;
              final isLast = index == stops.length - 1;

              // Scheduled clock time for this stop
              final stopTime = startTime.add(Duration(minutes: stop.minutesFromOrigin));
              final timeStr = _formatTime(stopTime);

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Stop time
                    SizedBox(
                      width: 55,
                      child: Text(
                        timeStr,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                          color: isCurrent ? AppColors.accentTomato : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Timeline line and node indicator
                    SizedBox(
                      width: 24,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          if (!isLast)
                            Positioned(
                              top: 14,
                              bottom: 0,
                              child: Container(
                                width: 2.5,
                                color: isPassed
                                    ? AppColors.primaryYellow
                                    : AppColors.borderLight,
                              ),
                            ),
                          // Node Icon / Circle
                          Container(
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCurrent
                                  ? AppColors.accentTomato
                                  : isPassed
                                      ? AppColors.primaryYellow
                                      : Colors.white,
                              border: Border.all(
                                color: isCurrent
                                    ? AppColors.accentTomato
                                    : isPassed
                                        ? AppColors.primaryYellow
                                        : AppColors.textSecondary.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: isPassed
                                ? const Icon(Icons.check, size: 10, color: AppColors.textPrimary)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Stop Name & Gujarati Name & Special Badges
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    stop.name,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: isBoarding || isDestination || isCurrent
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isPassed
                                          ? AppColors.textSecondary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (isBoarding) ...[
                                  const SizedBox(width: 6),
                                  _buildStopBadge('Your Boarding', AppColors.primaryYellow, AppColors.textPrimary),
                                ] else if (isDestination) ...[
                                  const SizedBox(width: 6),
                                  _buildStopBadge('Your Stop', const Color(0xFFC8E6C9), const Color(0xFF2E7D32)),
                                ],
                              ],
                            ),
                            Text(
                              stop.gujaratiName,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStopBadge(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }
}
