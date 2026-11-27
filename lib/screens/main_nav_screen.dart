import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state.dart';
import '../../data/destinations_data.dart';
import 'home/home_tab.dart';
import 'track/track_tab.dart';
import 'ticket/tickets_tab.dart';
import 'profile/profile_tab.dart';
import 'pass/apply_pass_screen.dart';
import 'notifications/notification_center_screen.dart';
import 'bus_detail/bus_detail_screen.dart';

class MainNavScreen extends StatefulWidget {
  final int initialTab;

  const MainNavScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  late int _currentIndex;
  String? _trackPrefillFromId;
  String? _trackPrefillToId;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  void _handleStartRouteSearch(String fromId, String toId, String fromName, String toName) {
    setState(() {
      _trackPrefillFromId = fromId;
      _trackPrefillToId = toId;
      _currentIndex = 1; // switch to Track tab
    });
  }

  void _openPassFlow() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ApplyPassScreen()),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const NotificationCenterScreen()),
    );
  }

  void _openBusDetail(String busId, String fromId, String toId) {
    final appState = context.read<AppState>();
    final bus = appState.simulation.getBusById(busId);
    if (bus == null) return;
    final line = appState.simulation.getLineById(bus.lineId);
    if (line == null) return;
    final fromDest = findDestinationById(fromId) ?? vadodaraDestinations.first;
    final toDest = findDestinationById(toId) ?? vadodaraDestinations[1];

    final searchResults = appState.simulation.searchBuses(
      fromDestinationId: fromDest.id,
      toDestinationId: toDest.id,
      alwaysOn: true,
    );

    final res = searchResults.isNotEmpty
        ? searchResults.first
        : appState.simulation.searchBuses(
            fromDestinationId: 'manjalpur',
            toDestinationId: 'railway_station',
          ).first;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BusDetailScreen(
          bus: bus,
          line: line,
          boardingDestination: fromDest,
          destination: toDest,
          searchResult: res,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final activeTicketCount = appState.activeTickets.length;

    final List<Widget> tabs = [
      HomeTab(
        onNavigateTab: _onTabTapped,
        onStartRouteSearch: _handleStartRouteSearch,
        onOpenNotifications: _openNotifications,
        onOpenPassFlow: _openPassFlow,
        onOpenBusDetail: _openBusDetail,
      ),
      TrackTab(
        initialFromId: _trackPrefillFromId,
        initialToId: _trackPrefillToId,
      ),
      TicketsTab(
        onApplyPass: _openPassFlow,
      ),
      const ProfileTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.borderLight, width: 1.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
                _buildNavItem(1, Icons.explore_rounded, Icons.explore_outlined, 'Track'),
                _buildNavItem(2, Icons.confirmation_number_rounded, Icons.confirmation_number_outlined, 'Tickets', badgeCount: activeTicketCount),
                _buildNavItem(3, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label, {
    int badgeCount = 0,
  }) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : inactiveIcon,
                  size: 22,
                  color: AppColors.textPrimary,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.accentTomato,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                      child: Text(
                        '$badgeCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
