import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../models/bus.dart';
import '../../providers/app_state.dart';
import '../../data/destinations_data.dart';
import 'widgets/home_map_card.dart';
import 'widgets/quick_action_tiles.dart';
import 'widgets/travel_calendar.dart';
import 'widgets/onboard_card.dart';
import 'widgets/active_pass_banner.dart';
import 'widgets/popular_routes_bar.dart';
import 'widgets/nearby_stops_card.dart';

class HomeTab extends StatelessWidget {
  final Function(int tabIndex) onNavigateTab;
  final Function(String fromId, String toId, String fromName, String toName) onStartRouteSearch;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenPassFlow;
  final Function(String busId, String fromId, String toId) onOpenBusDetail;

  const HomeTab({
    super.key,
    required this.onNavigateTab,
    required this.onStartRouteSearch,
    required this.onOpenNotifications,
    required this.onOpenPassFlow,
    required this.onOpenBusDetail,
  });

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.profile;
    final activeTickets = appState.activeTickets;
    final activePass = appState.primaryActivePass;
    final unreadCount = appState.unreadNotificationCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryYellow,
          backgroundColor: Colors.white,
          onRefresh: () async {
            // Re-render and tick
            await Future.delayed(const Duration(milliseconds: 300));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header (Reference A)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${profile.name.split(" ").first}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Where do you want to go?',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Bell Notification Icon with badge
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              onPressed: onOpenNotifications,
                              icon: const Icon(Icons.notifications_outlined, size: 24),
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.surface,
                                shape: const CircleBorder(),
                                side: const BorderSide(color: AppColors.borderLight, width: 1.2),
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.accentTomato,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                  child: Text(
                                    '$unreadCount',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        // User Avatar
                        GestureDetector(
                          onTap: () => onNavigateTab(3), // Navigate to Profile tab
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(profile.avatarColorValue),
                            child: Text(
                              profile.name.isNotEmpty ? profile.name[0] : 'U',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Top Transit Map Card (Reference A)
                HomeMapCard(
                  onTap: () => onNavigateTab(1), // Open Track tab
                ),
                const SizedBox(height: 16),

                // 3. Quick Action Tiles (Reference A)
                QuickActionTiles(
                  onPlanTrip: () => onNavigateTab(1),
                  onTrackBus: () => onNavigateTab(1),
                  onApplyPass: onOpenPassFlow,
                  onMyTickets: () => onNavigateTab(2),
                ),
                const SizedBox(height: 16),

                // 4. Saved Places Chips
                Row(
                  children: [
                    const Icon(Icons.bookmark_border_rounded, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    const Text(
                      'Saved Places:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: profile.savedPlaces.map((sp) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text('${sp.label}: ${sp.destinationName}'),
                                avatar: Icon(
                                  sp.label.toLowerCase().contains('home')
                                      ? Icons.home_rounded
                                      : Icons.school_rounded,
                                  size: 14,
                                  color: AppColors.textPrimary,
                                ),
                                backgroundColor: AppColors.surface,
                                side: const BorderSide(color: AppColors.borderLight),
                                shape: const StadiumBorder(),
                                onPressed: () {
                                  // Pre-fill search with this destination
                                  onStartRouteSearch(
                                    'manjalpur',
                                    sp.destinationId,
                                    'Manjalpur',
                                    sp.destinationName,
                                  );
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 5. "On your bus now" / "Upcoming" (Reference A "Onboard" style)
                if (activeTickets.isNotEmpty || appState.activeTrackedBusId != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Onboard',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => onNavigateTab(2), // View History in Tickets tab
                        child: const Text(
                          'View History',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentTomato,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (activeTickets.isNotEmpty)
                    ...activeTickets.map((t) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: OnboardCard(
                          plateNumber: t.busPlateNumber,
                          routeNumber: t.routeNumber,
                          driverName: 'Ramesh Patel',
                          pickUpStop: t.fromStop,
                          destinationStop: t.toStop,
                          liveEtaText: 'Onboard',
                          isAc: t.isAc,
                          onTap: () => onOpenBusDetail(t.busId, 'manjalpur', 'railway_station'),
                        ),
                      );
                    })
                  else if (appState.activeTrackedBusId != null) ...[
                    Builder(builder: (context) {
                      final bus = appState.simulation.getBusById(appState.activeTrackedBusId!);
                      final fromId = appState.activeBoardingDestinationId ?? 'manjalpur';
                      final toId = appState.activeDestinationId ?? 'railway_station';
                      final fromDest = findDestinationById(fromId);
                      final toDest = findDestinationById(toId);

                      if (bus != null) {
                        final liveState = appState.simulation.getLiveTrackingState(
                          busId: bus.id,
                          boardingDestinationId: fromId,
                          destinationId: toId,
                        );

                        return OnboardCard(
                          plateNumber: bus.plateNumber,
                          routeNumber: bus.routeNumber,
                          driverName: bus.driverName,
                          pickUpStop: fromDest?.name ?? 'Boarding Stop',
                          destinationStop: toDest?.name ?? 'Destination',
                          liveEtaText: '${liveState.etaToUserStopMinutes} min',
                          isAc: bus.type.isAc,
                          onTap: () => onOpenBusDetail(bus.id, fromId, toId),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 12),
                ],

                // 6. Active Pass Summary Card (if any)
                if (activePass != null) ...[
                  ActivePassBanner(
                    pass: activePass,
                    onShowPass: () => onNavigateTab(2), // Open tickets tab (Passes)
                  ),
                  const SizedBox(height: 18),
                ],

                // 7. Monthly Travel Calendar Card
                TravelCalendarCard(
                  trips: appState.tripHistory,
                  onTripUpdated: () {},
                ),
                const SizedBox(height: 18),

                // 8. Popular Routes Bar (horizontal scroll with live ETAs)
                PopularRoutesBar(
                  onRouteSelected: onStartRouteSearch,
                ),
                const SizedBox(height: 18),

                // 9. Nearby Stops Card
                NearbyStopsCard(
                  onOpenMap: () => onNavigateTab(1),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
