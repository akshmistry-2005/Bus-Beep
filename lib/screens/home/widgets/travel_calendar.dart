import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../models/trip_history.dart';

class TravelCalendarCard extends StatefulWidget {
  final List<TripHistoryItem> trips;
  final VoidCallback? onTripUpdated;

  const TravelCalendarCard({
    super.key,
    required this.trips,
    this.onTripUpdated,
  });

  @override
  State<TravelCalendarCard> createState() => _TravelCalendarCardState();
}

class _TravelCalendarCardState extends State<TravelCalendarCard> {
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month, 1);
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final firstWeekday = _displayedMonth.weekday; // 1 = Mon, 7 = Sun

    // Group trips for displayed month
    final Map<int, List<TripHistoryItem>> dayTrips = {};
    for (final trip in widget.trips) {
      if (trip.timestamp.year == _displayedMonth.year &&
          trip.timestamp.month == _displayedMonth.month) {
        dayTrips.putIfAbsent(trip.timestamp.day, () => []).add(trip);
      }
    }

    final totalRidingDays = dayTrips.keys.length;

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
          // Month navigation header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.accentTomato),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('MMMM yyyy').format(_displayedMonth),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _previousMonth,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 14),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _nextMonth,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Day of week headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((day) => SizedBox(
                      width: 32,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),

          // Calendar Grid
          _buildMonthGrid(daysInMonth, firstWeekday, dayTrips, now),
          const SizedBox(height: 14),

          // Legend and friendly stat line
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Friendly stat line
              Expanded(
                child: Text(
                  totalRidingDays > 0
                      ? 'You rode on $totalRidingDays days this month 🎉'
                      : 'No trips recorded yet this month',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              // Legend
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLegendItem('Ticket', AppColors.calendarTicket),
                  const SizedBox(width: 8),
                  _buildLegendItem('Pass', AppColors.calendarPass),
                  const SizedBox(width: 8),
                  _buildLegendItem('Both', AppColors.calendarBoth),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthGrid(
    int daysInMonth,
    int firstWeekday,
    Map<int, List<TripHistoryItem>> dayTrips,
    DateTime now,
  ) {
    final List<Widget> dayWidgets = [];

    // Empty spaces before first day of month (Monday = 1)
    for (int i = 1; i < firstWeekday; i++) {
      dayWidgets.add(const SizedBox(width: 34, height: 34));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final trips = dayTrips[day] ?? [];
      final bool isToday = now.year == _displayedMonth.year &&
          now.month == _displayedMonth.month &&
          now.day == day;

      Color? bgColor;
      if (trips.isNotEmpty) {
        final hasTicket = trips.any((t) => t.paymentType == TripPaymentType.ticket);
        final hasPass = trips.any((t) => t.paymentType == TripPaymentType.pass);

        if (hasTicket && hasPass) {
          bgColor = AppColors.calendarBoth;
        } else if (hasTicket) {
          bgColor = AppColors.calendarTicket;
        } else {
          bgColor = AppColors.calendarPass;
        }
      }

      dayWidgets.add(
        GestureDetector(
          onTap: trips.isNotEmpty
              ? () => _showDayTripsSheet(context, day, trips)
              : null,
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor ?? Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: isToday
                  ? Border.all(color: AppColors.textPrimary, width: 2)
                  : null,
            ),
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isToday || trips.isNotEmpty ? FontWeight.w800 : FontWeight.w600,
                color: trips.isNotEmpty ? AppColors.textPrimary : AppColors.textPrimary.withOpacity(0.8),
              ),
            ),
          ),
        ),
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceAround,
      spacing: 6,
      runSpacing: 6,
      children: dayWidgets,
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _showDayTripsSheet(BuildContext context, int day, List<TripHistoryItem> trips) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final dateStr = DateFormat('EEEE, d MMMM yyyy').format(
          DateTime(_displayedMonth.year, _displayedMonth.month, day),
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${trips.length} trip${trips.length > 1 ? "s" : ""} on this day',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ...trips.map((trip) {
                final isPass = trip.paymentType == TripPaymentType.pass;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryYellow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          trip.routeNumber,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${trip.fromStop} → ${trip.toStop}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${DateFormat("h:mm a").format(trip.timestamp)} • ${trip.busPlateNumber}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPass ? AppColors.calendarPass.withOpacity(0.3) : AppColors.calendarTicket.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isPass ? 'Pass' : '₹${trip.farePaid}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isPass ? const Color(0xFFB78103) : const Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
