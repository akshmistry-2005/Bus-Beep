import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/colors.dart';
import '../../../models/bus.dart';
import '../../../models/bus_stop.dart';
import '../../../models/bus_search_result.dart';

class LiveBusMapSection extends StatefulWidget {
  final Bus bus;
  final List<BusStop> stops;
  final List<LatLng> polyline;
  final BusStop boardingStop;
  final BusStop destinationStop;
  final BusLiveTrackingState trackingState;

  const LiveBusMapSection({
    super.key,
    required this.bus,
    required this.stops,
    required this.polyline,
    required this.boardingStop,
    required this.destinationStop,
    required this.trackingState,
  });

  @override
  State<LiveBusMapSection> createState() => _LiveBusMapSectionState();
}

class _LiveBusMapSectionState extends State<LiveBusMapSection> {
  final MapController _mapController = MapController();
  bool _followBus = true;
  bool _isFullScreen = false;

  @override
  void didUpdateWidget(LiveBusMapSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_followBus) {
      _mapController.move(
        LatLng(widget.trackingState.currentLat, widget.trackingState.currentLng),
        _mapController.camera.zoom,
      );
    }
  }

  void _recenter() {
    _mapController.move(
      LatLng(widget.trackingState.currentLat, widget.trackingState.currentLng),
      14.5,
    );
    setState(() => _followBus = true);
  }

  @override
  Widget build(BuildContext context) {
    final busPos = LatLng(widget.trackingState.currentLat, widget.trackingState.currentLng);
    final headingRad = (widget.trackingState.heading * pi) / 180.0;

    // Split polyline into traveled and upcoming
    final ratio = widget.trackingState.traveledPolylineRatio;
    final splitIndex = (widget.polyline.length * ratio).floor().clamp(0, widget.polyline.length);
    final traveledPoly = widget.polyline.take(splitIndex + 1).toList();
    final upcomingPoly = widget.polyline.skip(max(0, splitIndex - 1)).toList();

    Widget mapWidget = Container(
      height: _isFullScreen ? MediaQuery.of(context).size.height * 0.75 : 300,
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECEF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: busPos,
              initialZoom: 14.5,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture && _followBus) {
                  setState(() => _followBus = false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vadodara.busbuddy',
                errorTileCallback: (tile, error, stackTrace) {},
              ),

              // Route Polylines: Traveled (dimmed) vs Ahead (bold)
              if (traveledPoly.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: traveledPoly,
                      color: const Color(0xFFB0BEC5).withOpacity(0.85),
                      strokeWidth: 4.0,
                    ),
                  ],
                ),
              if (upcomingPoly.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: upcomingPoly,
                      color: AppColors.accentTomato,
                      strokeWidth: 5.5,
                    ),
                  ],
                ),

              // Stops markers + Boarding Pin + Destination Flag + Rotating Bus Marker
              MarkerLayer(
                markers: [
                  // Stops as dots
                  ...widget.stops.map((stop) {
                    final isBoarding = stop.id == widget.boardingStop.id;
                    final isDestination = stop.id == widget.destinationStop.id;

                    if (isBoarding) {
                      return Marker(
                        point: LatLng(stop.latitude, stop.longitude),
                        width: 36,
                        height: 36,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.primaryYellow,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black26, blurRadius: 4),
                            ],
                          ),
                          child: const Icon(Icons.person_pin_circle_rounded, color: AppColors.textPrimary, size: 22),
                        ),
                      );
                    }

                    if (isDestination) {
                      return Marker(
                        point: LatLng(stop.latitude, stop.longitude),
                        width: 32,
                        height: 32,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFF2E7D32),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black26, blurRadius: 4),
                            ],
                          ),
                          child: const Icon(Icons.flag_rounded, color: Colors.white, size: 18),
                        ),
                      );
                    }

                    return Marker(
                      point: LatLng(stop.latitude, stop.longitude),
                      width: 14,
                      height: 14,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.textPrimary, width: 2),
                        ),
                      ),
                    );
                  }),

                  // Smooth rotating Bus Marker with floating ETA chip
                  Marker(
                    point: busPos,
                    width: 72,
                    height: 72,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Floating ETA chip above bus
                        Positioned(
                          top: -12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B2118),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 3),
                              ],
                            ),
                            child: Text(
                              widget.trackingState.etaToUserStopMinutes > 0
                                  ? '${widget.trackingState.etaToUserStopMinutes}m'
                                  : 'Here!',
                              style: const TextStyle(
                                color: AppColors.primaryYellow,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        // Rotating bus icon
                        Transform.rotate(
                          angle: headingRad,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primaryYellow,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF2B2118), width: 2.2),
                              boxShadow: const [
                                BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
                              ],
                            ),
                            child: const Icon(
                              Icons.navigation_rounded,
                              size: 22,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Floating controls overlay: Follow bus, Recenter, Fullscreen
          Positioned(
            right: 12,
            top: 12,
            child: Column(
              children: [
                _buildMapButton(
                  icon: _followBus ? Icons.gps_fixed_rounded : Icons.gps_not_fixed_rounded,
                  color: _followBus ? AppColors.accentTomato : AppColors.textPrimary,
                  tooltip: 'Follow Bus',
                  onTap: () {
                    setState(() => _followBus = !_followBus);
                    if (_followBus) _recenter();
                  },
                ),
                const SizedBox(height: 8),
                _buildMapButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Recenter',
                  onTap: _recenter,
                ),
                const SizedBox(height: 8),
                _buildMapButton(
                  icon: _isFullScreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                  tooltip: 'Expand Map',
                  onTap: () {
                    setState(() => _isFullScreen = !_isFullScreen);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Live Route Radar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${widget.bus.plateNumber} • Live',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.accentTomato,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        mapWidget,
      ],
    );
  }

  Widget _buildMapButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color color = AppColors.textPrimary,
  }) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 20, color: color),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onTap,
      ),
    );
  }
}
