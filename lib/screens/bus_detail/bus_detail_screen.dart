import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/badge_chip.dart';
import '../../core/widgets/pulse_dot.dart';
import '../../models/bus.dart';
import '../../models/bus_line.dart';
import '../../models/bus_stop.dart';
import '../../models/destination.dart';
import '../../models/bus_search_result.dart';
import '../../models/ticket.dart';
import '../../models/pass.dart';
import '../../providers/app_state.dart';
import '../ticket/ticket_purchase_modal.dart';
import '../ticket/ticket_screen.dart';
import 'widgets/seat_map_view.dart';
import 'widgets/live_bus_map.dart';
import 'widgets/stops_timeline.dart';

class BusDetailScreen extends StatefulWidget {
  final Bus bus;
  final BusLine line;
  final Destination boardingDestination;
  final Destination destination;
  final BusSearchResult searchResult;

  const BusDetailScreen({
    super.key,
    required this.bus,
    required this.line,
    required this.boardingDestination,
    required this.destination,
    required this.searchResult,
  });

  @override
  State<BusDetailScreen> createState() => _BusDetailScreenState();
}

class _BusDetailScreenState extends State<BusDetailScreen> {
  void _openNotifyMenu(AppState appState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        final currentAlert = appState.notifications.hasAlertForBus(widget.bus.id);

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
                  decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Notify Me When Bus Arrives',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Get notified on your phone before Bus ${widget.line.routeNumber} reaches ${widget.boardingDestination.name}.',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              _buildAlertOption('When it arrives at stop (0 min)', 0, appState),
              _buildAlertOption('2 minutes before arriving', 2, appState),
              _buildAlertOption('5 minutes before arriving', 5, appState),
              if (currentAlert) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () {
                    appState.notifications.removeBusArrivalAlert(widget.bus.id);
                    Navigator.pop(context);
                    setState(() {});
                  },
                  icon: const Icon(Icons.notifications_off_outlined, color: AppColors.accentTomato),
                  label: const Text('Turn off alerts for this bus', style: TextStyle(color: AppColors.accentTomato)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertOption(String title, int minutes, AppState appState) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.alarm_on_rounded, color: AppColors.primaryYellow),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      onTap: () {
        appState.notifications.setBusArrivalAlert(widget.bus.id, minutes);
        Navigator.pop(context);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Alert set for Bus ${widget.line.routeNumber}! 🔔'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Live tracking state from simulation engine
    final trackingState = appState.simulation.getLiveTrackingState(
      busId: widget.bus.id,
      boardingDestinationId: widget.boardingDestination.id,
      destinationId: widget.destination.id,
    );

    final line = trackingState.line;
    final bus = trackingState.bus;
    final direction = trackingState.direction;
    final stops = line.getStops(direction);
    final polyline = line.getPolyline(direction);

    final boardingStop = stops.firstWhere(
      (s) => s.destinationId == widget.boardingDestination.id,
      orElse: () => stops.first,
    );
    final destStop = stops.firstWhere(
      (s) => s.destinationId == widget.destination.id,
      orElse: () => stops.last,
    );

    // Active ticket for this bus
    final existingTicket = appState.tickets.cast().firstWhere(
      (t) => t.status == TicketStatus.active && t.busId == bus.id,
      orElse: () => null,
    );

    // Valid pass for this route
    final validPass = appState.passes.cast().firstWhere(
      (p) => p.status == PassStatus.active &&
          p.isCurrentlyValid &&
          (p.fromDestination.toLowerCase().contains(widget.boardingDestination.name.toLowerCase()) ||
           p.toDestination.toLowerCase().contains(widget.destination.name.toLowerCase())),
      orElse: () => null,
    );

    final hasArrivalAlert = appState.notifications.hasAlertForBus(bus.id);
    final isBusAtBoarding = trackingState.isAtUserStop || trackingState.etaToUserStopMinutes <= 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Route ${line.routeNumber} Details'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              hasArrivalAlert ? Icons.notifications_active_rounded : Icons.notifications_outlined,
              color: hasArrivalAlert ? AppColors.accentTomato : AppColors.textPrimary,
            ),
            tooltip: 'Arrival Alert',
            onPressed: () => _openNotifyMenu(appState),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Card (Route, Plate, Drivers, Status Banner & Big ETA)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.borderLight, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Banner following real simulated progress
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: isBusAtBoarding
                              ? const Color(0xFFE8F5E9)
                              : AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isBusAtBoarding
                                ? const Color(0xFFA5D6A7)
                                : AppColors.borderLight,
                          ),
                        ),
                        child: Row(
                          children: [
                            PulseDot(
                              size: 7,
                              color: isBusAtBoarding
                                  ? const Color(0xFF2E7D32)
                                  : AppColors.accentTomato,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                trackingState.statusBannerText,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isBusAtBoarding
                                      ? const Color(0xFF1B5E20)
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Route Badge & Details
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RouteBadge(
                            routeNumber: line.routeNumber,
                            color: Color(line.colorValue),
                            size: 50,
                            fontSize: 19,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.destinationBoardText(direction),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Text(
                                      bus.plateNumber,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textSecondary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    BusTagChip(
                                      label: bus.type.shortTag,
                                      backgroundColor: bus.type.isAc
                                          ? const Color(0xFFE3F2FD)
                                          : const Color(0xFFFFF3E0),
                                      textColor: bus.type.isAc
                                          ? const Color(0xFF1976D2)
                                          : const Color(0xFFE65100),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Big Live ETA
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                trackingState.etaToUserStopMinutes > 0
                                    ? '${trackingState.etaToUserStopMinutes} min'
                                    : 'At stop',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Text(
                                'to your stop',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: AppColors.borderLight),
                      const SizedBox(height: 12),

                      // Driver and Conductor (Section 5.4)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStaffInfo('Driver', bus.driverName, Icons.drive_eta_rounded),
                          _buildStaffInfo('Conductor', bus.conductorName, Icons.badge_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Seat Map (Top view of bus, 4 colors, view-only tooltip)
                SeatMapView(
                  seats: bus.seats,
                  isAc: bus.type.isAc,
                  standingCount: bus.standingCount,
                  crowdLabel: bus.crowdLabel,
                ),
                const SizedBox(height: 18),

                // 3. Live Map Section (OpenStreetMap, real roads polyline, rotating bus marker)
                LiveBusMapSection(
                  bus: bus,
                  stops: stops,
                  polyline: polyline,
                  boardingStop: boardingStop,
                  destinationStop: destStop,
                  trackingState: trackingState,
                ),
                const SizedBox(height: 18),

                // 4. Stops Timeline
                StopsTimelineView(
                  stops: stops,
                  currentStopIndex: trackingState.passedStopsCount,
                  boardingDestinationId: widget.boardingDestination.id,
                  destinationId: widget.destination.id,
                  startTime: DateTime.now().subtract(Duration(minutes: stops[trackingState.passedStopsCount].minutesFromOrigin)),
                ),
              ],
            ),
          ),

          // 5. Sticky Bottom Action Bar with SafeArea for 3-button system nav
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: _buildStickyActionContent(
                    context,
                    appState,
                    existingTicket,
                    validPass,
                    isBusAtBoarding,
                    bus,
                    line,
                    boardingStop,
                    destStop,
                    direction,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffInfo(String role, String name, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: AppColors.surfaceSubtle,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: AppColors.textPrimary),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            Text(
              name,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStickyActionContent(
    BuildContext context,
    AppState appState,
    dynamic existingTicket,
    dynamic validPass,
    bool isBusAtBoarding,
    Bus bus,
    BusLine line,
    BusStop boardingStop,
    BusStop destStop,
    int direction,
  ) {
    // State A: User already has an active ticket for this bus
    if (existingTicket != null) {
      return ElevatedButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TicketScreen(ticket: existingTicket),
            ),
          );
        },
        child: const Text('View My Ticket 🎫'),
      );
    }

    // State B: User has a valid pass for this route
    if (validPass != null) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showPassDetails(context, validPass),
              child: const Text('Show Pass'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                TicketPurchaseModal.startFlow(
                  context: context,
                  bus: bus,
                  line: line,
                  currentStop: boardingStop,
                  defaultDestinationStop: destStop,
                  direction: direction,
                  skipConfirmation: true,
                );
              },
              child: const Text('Buy Ticket'),
            ),
          ),
        ],
      );
    }

    // State C: Bus has arrived or is approaching user's stop
    if (isBusAtBoarding) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryYellow,
          elevation: 2,
        ),
        onPressed: () {
          TicketPurchaseModal.startFlow(
            context: context,
            bus: bus,
            line: line,
            currentStop: boardingStop,
            defaultDestinationStop: destStop,
            direction: direction,
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.airplane_ticket_rounded, size: 20),
            SizedBox(width: 8),
            Text('I\'m on this bus (Buy Ticket)'),
          ],
        ),
      );
    }

    // State D: Bus is still on the way
    return Row(
      children: [
        // "Notify me" button
        Expanded(
          flex: 5,
          child: ElevatedButton.icon(
            onPressed: () => _openNotifyMenu(appState),
            icon: const Icon(Icons.notifications_active_outlined, size: 18),
            label: const Text('Notify me'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surfaceSubtle,
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.borderLight),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Advance ticket purchase button
        Expanded(
          flex: 6,
          child: ElevatedButton(
            onPressed: () {
              TicketPurchaseModal.startFlow(
                context: context,
                bus: bus,
                line: line,
                currentStop: boardingStop,
                defaultDestinationStop: destStop,
                direction: direction,
              );
            },
            child: const Text('Buy Ticket'),
          ),
        ),
      ],
    );
  }

  void _showPassDetails(BuildContext context, dynamic pass) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: pass.isAc ? const Color(0xFFE3F2FD) : const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        pass.isAc ? 'AC Bus Pass' : 'City Non-AC Pass',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: pass.isAc ? const Color(0xFF1976D2) : const Color(0xFFE65100),
                        ),
                      ),
                    ),
                    if (pass.isStudent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Student Concession',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${pass.fromDestination} ↔ ${pass.toDestination}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Pass ID: ${pass.id} • Issued to ${pass.passengerName}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    size: 140,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Valid until ${pass.validUntilFormatted} (${pass.daysRemaining} days left)',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2E7D32)),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
