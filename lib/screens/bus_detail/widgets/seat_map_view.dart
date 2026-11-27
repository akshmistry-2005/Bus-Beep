import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../models/seat.dart';

class SeatMapView extends StatelessWidget {
  final List<Seat> seats;
  final bool isAc;
  final int standingCount;
  final String crowdLabel;

  const SeatMapView({
    super.key,
    required this.seats,
    required this.isAc,
    required this.standingCount,
    required this.crowdLabel,
  });

  void _showSeatTooltip(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "City buses don't take seat bookings. Seats go to whoever sits first!",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2B2118),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final freeCount = seats.where((s) => s.isFree).length;
    final womenCount = seats.where((s) => s.category == SeatCategory.women && s.isFree).length;
    final accessibleCount = seats.where((s) => s.category == SeatCategory.accessible && s.isFree).length;

    final rowCount = isAc ? 7 : 8;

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
          // Section Title & Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Bus Occupancy',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Text(
                  crowdLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$freeCount seats free${standingCount > 0 ? ", plus $standingCount standing" : ", plenty of standing room"}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 16),

          // Top-down Bus Frame
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F6F0),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.textPrimary.withOpacity(0.35), width: 2.2),
            ),
            child: Column(
              children: [
                // Front Windshield & Driver Seat & Front Door
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Driver area
                    Row(
                      children: [
                        // Steering wheel icon
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B2118),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.radio_button_checked, size: 20, color: AppColors.primaryYellow),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Driver',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    // Front Door indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.textPrimary.withOpacity(0.2)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textPrimary),
                          SizedBox(width: 4),
                          Text(
                            'Front Door',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.borderLight),
                const SizedBox(height: 14),

                // Seat Rows (2x2 layout with central aisle)
                ...List.generate(rowCount, (rIndex) {
                  final rowNum = rIndex + 1;
                  final rowSeats = seats.where((s) => s.row == rowNum).toList();
                  final leftSeats = rowSeats.where((s) => s.column < 2).toList();
                  final rightSeats = rowSeats.where((s) => s.column >= 2).toList();

                  // Middle rear door between rows 4 & 5
                  final showRearDoor = rowNum == (isAc ? 4 : 5);

                  return Column(
                    children: [
                      Row(
                        children: [
                          // Left 2 seats
                          ...leftSeats.map((seat) => _buildSeatWidget(context, seat)),
                          // Aisle
                          Expanded(
                            child: Center(
                              child: Text(
                                '$rowNum',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ),
                          // Right 2 seats
                          ...rightSeats.map((seat) => _buildSeatWidget(context, seat)),
                        ],
                      ),
                      if (showRearDoor) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E0E0),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Rear Exit',
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ] else
                        const SizedBox(height: 10),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Legend directly below explaining counts
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _buildLegendChip('$freeCount Free', AppColors.seatFree, Icons.check),
              _buildLegendChip('${seats.length - freeCount} Occupied', AppColors.seatOccupied, Icons.person),
              _buildLegendChip('$womenCount Women', AppColors.seatWomen, Icons.female),
              _buildLegendChip('$accessibleCount Accessible', AppColors.seatAccessible, Icons.accessible_forward),
            ],
          ),
          const SizedBox(height: 12),

          // View-only friendly reminder note
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: AppColors.textSecondary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Seats can't be booked. First come, first seated!",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatWidget(BuildContext context, Seat seat) {
    Color bgColor;
    IconData? icon;
    Color iconColor;

    if (seat.isOccupied) {
      if (seat.category == SeatCategory.women) {
        bgColor = AppColors.seatWomenOccupied;
        icon = Icons.female;
        iconColor = Colors.white;
      } else if (seat.category == SeatCategory.accessible) {
        bgColor = AppColors.seatAccessibleOccupied;
        icon = Icons.accessible_forward;
        iconColor = Colors.white;
      } else {
        bgColor = AppColors.seatOccupied;
        icon = Icons.person;
        iconColor = AppColors.seatOccupiedDark;
      }
    } else {
      if (seat.category == SeatCategory.women) {
        bgColor = AppColors.seatWomen;
        icon = Icons.female;
        iconColor = const Color(0xFFC2185B);
      } else if (seat.category == SeatCategory.accessible) {
        bgColor = AppColors.seatAccessible;
        icon = Icons.accessible_forward;
        iconColor = const Color(0xFF1976D2);
      } else {
        bgColor = AppColors.seatFree;
        icon = null;
        iconColor = Colors.white;
      }
    }

    return GestureDetector(
      onTap: () => _showSeatTooltip(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: icon != null
            ? Icon(icon, size: 16, color: iconColor)
            : Center(
                child: Text(
                  '${seat.number}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLegendChip(String text, Color color, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, size: 10, color: Colors.white),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
