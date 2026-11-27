import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/fare_config.dart';
import '../../core/widgets/mascot.dart';
import '../../models/bus.dart';
import '../../models/bus_line.dart';
import '../../models/bus_stop.dart';
import '../../providers/app_state.dart';
import 'ticket_screen.dart';

class TicketPurchaseModal {
  static void startFlow({
    required BuildContext context,
    required Bus bus,
    required BusLine line,
    required BusStop currentStop,
    required BusStop defaultDestinationStop,
    required int direction,
    bool skipConfirmation = false,
  }) {
    if (skipConfirmation) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => _JourneyDetailsSheet(
          bus: bus,
          line: line,
          currentStop: currentStop,
          defaultDestinationStop: defaultDestinationStop,
          direction: direction,
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (modalContext) => _ConfirmBoardingSheet(
          bus: bus,
          line: line,
          currentStop: currentStop,
          defaultDestinationStop: defaultDestinationStop,
          direction: direction,
        ),
      );
    }
  }
}

class _ConfirmBoardingSheet extends StatelessWidget {
  final Bus bus;
  final BusLine line;
  final BusStop currentStop;
  final BusStop defaultDestinationStop;
  final int direction;

  const _ConfirmBoardingSheet({
    required this.bus,
    required this.line,
    required this.currentStop,
    required this.defaultDestinationStop,
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const BusMascot(size: 80, expression: MascotExpression.happy),
          const SizedBox(height: 16),
          const Text(
            'Confirm Your Bus',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
                fontFamily: 'Nunito',
              ),
              children: [
                const TextSpan(text: 'Are you currently on bus\n'),
                TextSpan(
                  text: '${bus.plateNumber} ',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.accentTomato),
                ),
                TextSpan(
                  text: '(Route ${line.routeNumber})?',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Not yet'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Step 2: Journey Sheet
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => _JourneyDetailsSheet(
                        bus: bus,
                        line: line,
                        currentStop: currentStop,
                        defaultDestinationStop: defaultDestinationStop,
                        direction: direction,
                      ),
                    );
                  },
                  child: const Text('Yes, I\'m on'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
);
  }
}

class _JourneyDetailsSheet extends StatefulWidget {
  final Bus bus;
  final BusLine line;
  final BusStop currentStop;
  final BusStop defaultDestinationStop;
  final int direction;

  const _JourneyDetailsSheet({
    required this.bus,
    required this.line,
    required this.currentStop,
    required this.defaultDestinationStop,
    required this.direction,
  });

  @override
  State<_JourneyDetailsSheet> createState() => _JourneyDetailsSheetState();
}

class _JourneyDetailsSheetState extends State<_JourneyDetailsSheet> {
  late BusStop _selectedDestination;
  int _passengerCount = 1;

  @override
  void initState() {
    super.initState();
    _selectedDestination = widget.defaultDestinationStop;
  }

  int _calculateSingleFare(BusStop dest) {
    final travelMinutes = dest.minutesFromOrigin - widget.currentStop.minutesFromOrigin;
    final distKm = (travelMinutes.abs() * 0.35).clamp(1.5, 30.0);
    return FareConfig.calculateFare(
      distanceKm: distKm,
      isAc: widget.bus.type.isAc,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stops = widget.line.getStops(widget.direction);
    final currentIdx = stops.indexWhere((s) => s.id == widget.currentStop.id);
    // Remaining stops after current stop
    final remainingStops = currentIdx != -1 && currentIdx < stops.length - 1
        ? stops.sublist(currentIdx + 1)
        : stops;

    final singleFare = _calculateSingleFare(_selectedDestination);
    final totalFare = singleFare * _passengerCount;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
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
          const Text(
            'Journey & Ticket Details',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Boarding Stop (Auto-filled)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                const Icon(Icons.trip_origin_rounded, size: 18, color: AppColors.accentTomato),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Boarding Stop (Current)',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      Text(
                        widget.currentStop.name,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Destination Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight, width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<BusStop>(
                isExpanded: true,
                value: remainingStops.any((s) => s.id == _selectedDestination.id)
                    ? _selectedDestination
                    : remainingStops.first,
                items: remainingStops.map((stop) {
                  final fareForStop = _calculateSingleFare(stop);
                  return DropdownMenuItem<BusStop>(
                    value: stop,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            stop.name,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '₹$fareForStop',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (newStop) {
                  if (newStop != null) setState(() => _selectedDestination = newStop);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Passenger Stepper (1 to 5)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Passengers',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                  Text(
                    'Max 5 passengers per ticket',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _passengerCount > 1
                        ? () => setState(() => _passengerCount--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    color: AppColors.textPrimary,
                  ),
                  Text(
                    '$_passengerCount',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  IconButton(
                    onPressed: _passengerCount < 5
                        ? () => setState(() => _passengerCount++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Fare breakdown
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹$singleFare × $_passengerCount passenger${_passengerCount > 1 ? "s" : ""}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                Text(
                  'Total: ₹$totalFare',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Pay Button (Section 5.5: "Pay ₹27")
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Trigger payment processing modal
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (ctx) => _PaymentProcessingDialog(
                  bus: widget.bus,
                  line: widget.line,
                  fromStop: widget.currentStop.name,
                  toStop: _selectedDestination.name,
                  passengerCount: _passengerCount,
                  totalFare: totalFare,
                ),
              );
            },
            child: Text('Pay ₹$totalFare'),
          ),
        ],
      ),
    ),
  ),
);
  }
}

class _PaymentProcessingDialog extends StatefulWidget {
  final Bus bus;
  final BusLine line;
  final String fromStop;
  final String toStop;
  final int passengerCount;
  final int totalFare;

  const _PaymentProcessingDialog({
    required this.bus,
    required this.line,
    required this.fromStop,
    required this.toStop,
    required this.passengerCount,
    required this.totalFare,
  });

  @override
  State<_PaymentProcessingDialog> createState() => _PaymentProcessingDialogState();
}

class _PaymentProcessingDialogState extends State<_PaymentProcessingDialog> {
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _processPayment();
  }

  Future<void> _processPayment() async {
    // 1.5 seconds believable processing animation
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final appState = context.read<AppState>();
    final ticket = await appState.buyTicket(
      fromStop: widget.fromStop,
      toStop: widget.toStop,
      routeNumber: widget.line.routeNumber,
      lineId: widget.line.id,
      busPlateNumber: widget.bus.plateNumber,
      busId: widget.bus.id,
      isAc: widget.bus.type.isAc,
      passengerCount: widget.passengerCount,
      farePaid: widget.totalFare,
    );

    setState(() => _isSuccess = true);

    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;
    Navigator.pop(context); // Close dialog

    // Rises like a movie-ticket confirmation (BookMyShow/District style)
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, anim, secAnim) => TicketScreen(ticket: ticket),
        transitionsBuilder: (context, anim, secAnim, child) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(curved),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BusMascot(
              size: 90,
              expression: _isSuccess ? MascotExpression.celebrating : MascotExpression.happy,
            ),
            const SizedBox(height: 20),
            Text(
              _isSuccess ? 'Payment Successful! 🎉' : 'Processing Payment...',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isSuccess
                ? 'Generating your official e-ticket...'
                : 'Connecting to UPI / Card gateway for ₹${widget.totalFare}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
