import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state.dart';
import '../../models/destination.dart';
import '../../data/destinations_data.dart';
import '../../data/popular_pairs_data.dart';
import 'results_screen.dart';

class TrackTab extends StatefulWidget {
  final String? initialFromId;
  final String? initialToId;

  const TrackTab({
    super.key,
    this.initialFromId,
    this.initialToId,
  });

  @override
  State<TrackTab> createState() => _TrackTabState();
}

class _TrackTabState extends State<TrackTab> with SingleTickerProviderStateMixin {
  late Destination _fromDestination;
  late Destination _toDestination;

  late AnimationController _swapAnimationController;
  late Animation<double> _swapRotation;

  bool _isLeaveNow = true;
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    // Default From: Manjalpur, To: Vadodara Railway Station
    _fromDestination = findDestinationById(widget.initialFromId ?? 'manjalpur') ??
        vadodaraDestinations.first;
    _toDestination = findDestinationById(widget.initialToId ?? 'railway_station') ??
        vadodaraDestinations[1];

    _swapAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _swapRotation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _swapAnimationController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(TrackTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFromId != null) {
      final f = findDestinationById(widget.initialFromId!);
      if (f != null) _fromDestination = f;
    }
    if (widget.initialToId != null) {
      final t = findDestinationById(widget.initialToId!);
      if (t != null) _toDestination = t;
    }
  }

  @override
  void dispose() {
    _swapAnimationController.dispose();
    super.dispose();
  }

  void _swapDestinations() {
    _swapAnimationController.forward(from: 0.0);
    setState(() {
      final temp = _fromDestination;
      _fromDestination = _toDestination;
      _toDestination = temp;
    });
  }

  void _chooseDestination({required bool isFrom}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DestinationSearchSheet(
        title: isFrom ? 'Select Boarding Point' : 'Select Destination',
        selectedId: isFrom ? _fromDestination.id : _toDestination.id,
        onSelected: (dest) {
          setState(() {
            if (isFrom) {
              _fromDestination = dest;
            } else {
              _toDestination = dest;
            }
          });
        },
      ),
    );
  }

  void _selectLeaveAtTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryYellow,
              onPrimary: AppColors.textPrimary,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _isLeaveNow = false;
      });
    }
  }

  void _findBuses() {
    final appState = context.read<AppState>();
    appState.addRecentSearch(
      fromId: _fromDestination.id,
      toId: _toDestination.id,
      fromName: _fromDestination.name,
      toName: _toDestination.name,
    );

    DateTime? departureTime;
    if (!_isLeaveNow) {
      final now = DateTime.now();
      departureTime = DateTime(
        now.year,
        now.month,
        now.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ResultsScreen(
          fromDestination: _fromDestination,
          toDestination: _toDestination,
          departureTime: departureTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final recentSearches = appState.recentSearches;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Find City Buses'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Card (From & To with Swap Animation)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderLight, width: 1.2),
              ),
              child: Column(
                children: [
                  // From Point
                  _buildLocationRow(
                    label: 'From (Boarding)',
                    dest: _fromDestination,
                    icon: Icons.trip_origin_rounded,
                    iconColor: AppColors.accentTomato,
                    onTap: () => _chooseDestination(isFrom: true),
                  ),
                  // Divider with big Swap button
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Divider(height: 28, color: AppColors.borderLight),
                      Center(
                        child: RotationTransition(
                          turns: _swapRotation,
                          child: InkWell(
                            onTap: _swapDestinations,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryYellow,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.swap_vert_rounded,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // To Point
                  _buildLocationRow(
                    label: 'To (Destination)',
                    dest: _toDestination,
                    icon: Icons.location_on_rounded,
                    iconColor: const Color(0xFF2E7D32),
                    onTap: () => _chooseDestination(isFrom: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Use My Current Location chip + Leave Now / Leave At (Horizontally scrollable to prevent overflow)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  // Current Location Button
                  OutlinedButton.icon(
                    onPressed: () {
                      // Set From to nearest destination
                      setState(() {
                        _fromDestination = findDestinationById('manjalpur')!;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Boarding set to nearest stop: Manjalpur Bus Stand'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.my_location_rounded, size: 15, color: AppColors.accentTomato),
                    label: const Text('Current location', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: const Size(0, 36),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Leave Now Chip
                  ChoiceChip(
                    label: const Text('Leave now'),
                    selected: _isLeaveNow,
                    onSelected: (val) {
                      setState(() => _isLeaveNow = true);
                    },
                  ),
                  const SizedBox(width: 8),
                  // Leave At Chip
                  ChoiceChip(
                    label: Text(_isLeaveNow ? 'Leave at' : _selectedTime.format(context)),
                    selected: !_isLeaveNow,
                    onSelected: (val) {
                      _selectLeaveAtTime();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Big Clear "Find Buses" Button
            ElevatedButton(
              onPressed: _findBuses,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.directions_bus_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Find Buses'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recent Searches
            if (recentSearches.isNotEmpty) ...[
              const Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...recentSearches.take(4).map((search) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    tileColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    leading: const Icon(Icons.history_rounded, color: AppColors.textSecondary),
                    title: Text(
                      '${search["fromName"]} → ${search["toName"]}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    trailing: const Icon(Icons.north_west_rounded, size: 16, color: AppColors.textSecondary),
                    onTap: () {
                      final f = findDestinationById(search["fromId"]!);
                      final t = findDestinationById(search["toId"]!);
                      if (f != null && t != null) {
                        setState(() {
                          _fromDestination = f;
                          _toDestination = t;
                        });
                        _findBuses();
                      }
                    },
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],

            // Popular Routes section
            const Text(
              'Popular Routes in Vadodara',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: popularRoutePairs.take(12).map((pair) {
                return ActionChip(
                  label: Text(pair.label),
                  avatar: const Icon(Icons.directions_bus, size: 14, color: AppColors.textPrimary),
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.borderLight),
                  onPressed: () {
                    final f = findDestinationById(pair.fromDestinationId);
                    final t = findDestinationById(pair.toDestinationId);
                    if (f != null && t != null) {
                      setState(() {
                        _fromDestination = f;
                        _toDestination = t;
                      });
                      _findBuses();
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow({
    required String label,
    required Destination dest,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dest.name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  dest.gujaratiName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _DestinationSearchSheet extends StatefulWidget {
  final String title;
  final String selectedId;
  final ValueChanged<Destination> onSelected;

  const _DestinationSearchSheet({
    required this.title,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  State<_DestinationSearchSheet> createState() => _DestinationSearchSheetState();
}

class _DestinationSearchSheetState extends State<_DestinationSearchSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Destination> _filtered = vadodaraDestinations;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text;
      setState(() {
        _filtered = vadodaraDestinations.where((d) => d.matchesQuery(q)).toList();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Search input field with autocomplete
          TextField(
            controller: _searchCtrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search 50+ areas, stations, stops...',
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () => _searchCtrl.clear(),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          // Results count
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${_filtered.length} locations available in Vadodara',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // List of destinations
          Expanded(
            child: ListView.separated(
              itemCount: _filtered.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.borderLight),
              itemBuilder: (context, index) {
                final dest = _filtered[index];
                final isSelected = dest.id == widget.selectedId;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryYellow : AppColors.surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.place_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          dest.name,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        dest.gujaratiName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    dest.stops.join(' • '),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary.withOpacity(0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32))
                      : null,
                  onTap: () {
                    widget.onSelected(dest);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
