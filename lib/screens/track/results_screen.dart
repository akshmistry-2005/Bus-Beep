import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/badge_chip.dart';
import '../../core/widgets/pulse_dot.dart';
import '../../core/widgets/mascot.dart';
import '../../models/bus.dart';
import '../../models/destination.dart';
import '../../models/bus_search_result.dart';
import '../../providers/app_state.dart';
import '../bus_detail/bus_detail_screen.dart';

enum BusFilter {
  all,
  ac,
  nonAc,
  seatsAvailable,
  lessCrowded,
}

enum BusSort {
  earliestArrival,
  lowestFare,
  fastestRoute,
}

class ResultsScreen extends StatefulWidget {
  final Destination fromDestination;
  final Destination toDestination;
  final DateTime? departureTime;

  const ResultsScreen({
    super.key,
    required this.fromDestination,
    required this.toDestination,
    this.departureTime,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late Destination _from;
  late Destination _to;
  BusFilter _selectedFilter = BusFilter.all;
  BusSort _selectedSort = BusSort.earliestArrival;

  @override
  void initState() {
    super.initState();
    _from = widget.fromDestination;
    _to = widget.toDestination;
  }

  void _swap() {
    setState(() {
      final t = _from;
      _from = _to;
      _to = t;
    });
  }

  List<BusSearchResult> _applyFiltersAndSort(List<BusSearchResult> raw) {
    var list = raw;

    // Filter
    switch (_selectedFilter) {
      case BusFilter.all:
        break;
      case BusFilter.ac:
        list = list.where((r) => r.isAc).toList();
        break;
      case BusFilter.nonAc:
        list = list.where((r) => !r.isAc).toList();
        break;
      case BusFilter.seatsAvailable:
        list = list.where((r) => r.freeSeats > 0).toList();
        break;
      case BusFilter.lessCrowded:
        list = list.where((r) => r.freeSeats > 8).toList();
        break;
    }

    // Sort
    switch (_selectedSort) {
      case BusSort.earliestArrival:
        list.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));
        break;
      case BusSort.lowestFare:
        list.sort((a, b) => a.fare.compareTo(b.fare));
        break;
      case BusSort.fastestRoute:
        list.sort((a, b) => a.travelDurationMinutes.compareTo(b.travelDurationMinutes));
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final alwaysOn = appState.profile.alwaysOnService;

    // Query simulation engine
    final allResults = appState.simulation.searchBuses(
      fromDestinationId: _from.id,
      toDestinationId: _to.id,
      departureTime: widget.departureTime,
      alwaysOn: alwaysOn,
    );

    final filteredResults = _applyFiltersAndSort(allResults);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Available Buses'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Journey Summary Header (From -> To with Swap)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.trip_origin, size: 14, color: AppColors.accentTomato),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _from.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: Color(0xFF2E7D32)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _to.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _swap,
                  icon: const Icon(Icons.swap_vert_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceSubtle,
                  ),
                ),
              ],
            ),
          ),

          // Horizontally Scrollable Filter Chips + Sort
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('All', BusFilter.all),
                const SizedBox(width: 8),
                _buildFilterChip('AC Electric', BusFilter.ac),
                const SizedBox(width: 8),
                _buildFilterChip('Non-AC', BusFilter.nonAc),
                const SizedBox(width: 8),
                _buildFilterChip('Seats Available', BusFilter.seatsAvailable),
                const SizedBox(width: 8),
                _buildFilterChip('Less Crowded', BusFilter.lessCrowded),
                const SizedBox(width: 8),
                // Sort Chip Popup
                PopupMenuButton<BusSort>(
                  initialValue: _selectedSort,
                  onSelected: (sort) => setState(() => _selectedSort = sort),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: BusSort.earliestArrival,
                      child: Text('Earliest arrival'),
                    ),
                    PopupMenuItem(
                      value: BusSort.lowestFare,
                      child: Text('Lowest fare'),
                    ),
                    PopupMenuItem(
                      value: BusSort.fastestRoute,
                      child: Text('Fastest route'),
                    ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.sort_rounded, size: 14),
                    label: Text(
                      _selectedSort == BusSort.earliestArrival
                          ? 'Earliest'
                          : _selectedSort == BusSort.lowestFare
                              ? 'Lowest Fare'
                              : 'Fastest',
                    ),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.borderLight),
                  ),
                ),
              ],
            ),
          ),

          // Bus Cards List
          Expanded(
            child: filteredResults.isEmpty
                ? _buildEmptyOrNightState(allResults.isEmpty, alwaysOn)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    itemCount: filteredResults.length,
                    itemBuilder: (context, index) {
                      final item = filteredResults[index];
                      return _buildBusCard(item, appState);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, BusFilter filter) {
    final isSelected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedFilter = filter);
      },
    );
  }

  Widget _buildBusCard(BusSearchResult item, AppState appState) {
    final hasAlert = appState.notifications.hasAlertForBus(item.bus.id);
    final color = Color(item.line.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Open Bus Detail Hero Screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => BusDetailScreen(
                bus: item.bus,
                line: item.line,
                boardingDestination: _from,
                destination: _to,
                searchResult: item,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Route Badge + Plate + Tags + ETA
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RouteBadge(routeNumber: item.routeNumber, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.destinationBoard,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              item.plateNumber,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.2,
                              ),
                            ),
                            BusTagChip(
                              label: item.bus.type.shortTag,
                              backgroundColor: item.isAc
                                  ? const Color(0xFFE3F2FD)
                                  : const Color(0xFFFFF3E0),
                              textColor: item.isAc
                                  ? const Color(0xFF1976D2)
                                  : const Color(0xFFE65100),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Live ETA Block
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const PulseDot(size: 6, color: AppColors.accentTomato),
                          const SizedBox(width: 5),
                          Text(
                            item.statusText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'arrives ${DateFormat("h:mm a").format(item.expectedArrivalTime)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Delay tag if any
              if (item.delayMinutes > 0) ...[
                DelayTag(delayMinutes: item.delayMinutes),
                const SizedBox(height: 10),
              ],

              // Middle Divider
              const Divider(height: 1, color: AppColors.borderLight),
              const SizedBox(height: 12),

              // Bottom details row: Crowd meter + Fare + Travel time + Notify Bell
              Row(
                children: [
                  // Seats & crowd meter (flexible with ellipsis to never overflow)
                  Flexible(
                    flex: 4,
                    child: CrowdIndicator(
                      freeSeats: item.freeSeats,
                      crowdLabel: item.crowdLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Fare
                  Text(
                    '₹${item.fare}',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Travel time & stops
                  Flexible(
                    flex: 4,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.schedule_rounded, size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '${item.travelDurationMinutes} min (${item.stopsCount} stops)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Notify Bell icon
                  IconButton(
                    icon: Icon(
                      hasAlert ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                      size: 20,
                      color: hasAlert ? AppColors.accentTomato : AppColors.textSecondary,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (hasAlert) {
                        appState.notifications.removeBusArrivalAlert(item.bus.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Alert removed for Bus ${item.routeNumber}'),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      } else {
                        appState.notifications.setBusArrivalAlert(item.bus.id, 2);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('We will alert you when Bus ${item.routeNumber} approaches ${item.boardingStop.name}!'),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                      setState(() {});
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyOrNightState(bool isNetworkEmpty, bool alwaysOn) {
    if (!alwaysOn && isNetworkEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              BusMascot(size: 110, expression: MascotExpression.sleepy),
              SizedBox(height: 18),
              Text(
                'Service has ended for today',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'First bus tomorrow at 5:45 AM.\nTurn on "Always-on service" in Profile to simulate round-the-clock buses.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BusMascot(size: 100, expression: MascotExpression.waiting),
            const SizedBox(height: 18),
            const Text(
              'No direct buses found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try changing your boarding point to Vadodara Railway Station or Alkapuri to connect to ${_to.name}.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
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
