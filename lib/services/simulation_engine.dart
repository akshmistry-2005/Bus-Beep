import 'dart:async';
import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../models/bus.dart';
import '../models/bus_line.dart';
import '../models/bus_search_result.dart';
import '../models/seat.dart';
import '../data/routes_data.dart';
import '../data/fleet_data.dart';
import '../core/constants/fare_config.dart';
import 'bus_data_source.dart';

class SimulationEngine implements IBusDataSource {
  static final SimulationEngine _instance = SimulationEngine._internal();
  factory SimulationEngine() => _instance;
  SimulationEngine._internal();

  Timer? _timer;
  final StreamController<DateTime> _tickController = StreamController<DateTime>.broadcast();
  @override
  Stream<DateTime> get tickStream => _tickController.stream;

  late final int _sessionSeed;
  final Map<String, int> _busDelayMap = {};
  final Map<String, double> _busOccupancyBaseMap = {};

  bool _isInitialized = false;

  @override
  void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;

    // Seed per session
    _sessionSeed = DateTime.now().millisecondsSinceEpoch % 100000;
    final rand = Random(_sessionSeed);

    // Assign consistent delays and base occupancies for this session
    for (final bus in vadodaraFleet) {
      // Delays mostly 0 to 4 min, occasionally up to 7 min
      final roll = rand.nextDouble();
      int delay = 0;
      if (roll < 0.3) {
        delay = 0;
      } else if (roll < 0.6) {
        delay = 1 + rand.nextInt(3); // 1, 2, 3
      } else if (roll < 0.85) {
        delay = 4 + rand.nextInt(3); // 4, 5, 6
      } else {
        delay = -1; // 1 min early
      }
      _busDelayMap[bus.id] = delay;
      _busOccupancyBaseMap[bus.id] = 0.4 + rand.nextDouble() * 0.4;
    }

    // Start 1-second clock tick
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      _updateLiveBusPositions(now);
      _tickController.add(now);
    });

    // Run initial position update
    _updateLiveBusPositions(DateTime.now());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tickController.close();
    _isInitialized = false;
  }

  @override
  Bus? getBusById(String busId) => findBusById(busId);

  @override
  BusLine? getLineById(String lineId) => findBusLineById(lineId);

  @override
  BusLine? getLineByRouteNumber(String routeNumber) => findBusLineByRouteNumber(routeNumber);

  /// Computes time of day in decimal minutes from midnight (0.0 to 1440.0)
  double _timeToMinutes(DateTime dt) {
    return dt.hour * 60.0 + dt.minute + dt.second / 60.0;
  }

  /// Calculates bus position, heading, movement state, and seat states for any given moment
  void _updateLiveBusPositions(DateTime currentTime) {
    final curMinutes = _timeToMinutes(currentTime);

    for (final bus in vadodaraFleet) {
      final line = findBusLineById(bus.lineId);
      if (line == null) continue;

      final delay = _busDelayMap[bus.id] ?? 0;
      bus.delayMinutes = delay;

      // Calculate trip timing for this bus
      final busIndex = int.tryParse(bus.id.replaceAll('bus_', '')) ?? 1;
      final tripCycle = max(35, (line.stopsA.last.minutesFromOrigin * 2) + 12); // Round-trip duration
      final slotOffset = (busIndex * 17 + (line.routeNumber.hashCode.abs() % 13)) % tripCycle;

      // Scheduled start for current or next trip
      final effectiveTime = curMinutes - delay;
      final cycleCount = (effectiveTime - slotOffset) / tripCycle;
      final cycleIndex = cycleCount.floor();
      final minuteIntoCycle = (effectiveTime - slotOffset) - (cycleIndex * tripCycle);

      final oneWayDuration = line.stopsA.last.minutesFromOrigin;
      final terminalDwell = 6;

      int direction = 0;
      double tripElapsed = 0.0;
      bool isDwellingAtTerminal = false;

      if (minuteIntoCycle < oneWayDuration) {
        direction = 0;
        tripElapsed = minuteIntoCycle;
      } else if (minuteIntoCycle < oneWayDuration + terminalDwell) {
        direction = 0;
        tripElapsed = oneWayDuration.toDouble();
        isDwellingAtTerminal = true;
      } else if (minuteIntoCycle < oneWayDuration + terminalDwell + oneWayDuration) {
        direction = 1;
        tripElapsed = minuteIntoCycle - (oneWayDuration + terminalDwell);
      } else {
        direction = 1;
        tripElapsed = oneWayDuration.toDouble();
        isDwellingAtTerminal = true;
      }

      bus.direction = direction;
      bus.tripDurationMinutes = oneWayDuration;

      final stops = line.getStops(direction);
      final polyline = line.getPolyline(direction);

      // Interpolate along polyline
      final progressRatio = (tripElapsed / max(1.0, oneWayDuration)).clamp(0.0, 1.0);
      final polyIdxFloat = progressRatio * (polyline.length - 1);
      final pIndex = polyIdxFloat.floor();
      final pFrac = polyIdxFloat - pIndex;

      if (polyline.isNotEmpty) {
        final pt1 = polyline[pIndex.clamp(0, polyline.length - 1)];
        final pt2 = polyline[min(pIndex + 1, polyline.length - 1)];

        bus.currentLatitude = pt1.latitude + (pt2.latitude - pt1.latitude) * pFrac;
        bus.currentLongitude = pt1.longitude + (pt2.longitude - pt1.longitude) * pFrac;

        // Heading in degrees
        final dLat = pt2.latitude - pt1.latitude;
        final dLng = pt2.longitude - pt1.longitude;
        if (dLat != 0 || dLng != 0) {
          final rad = atan2(dLng, dLat);
          bus.currentHeading = (rad * 180 / pi + 360) % 360;
        }
      }

      // Determine current and next stop
      int passedStopIdx = 0;
      for (int i = 0; i < stops.length; i++) {
        if (tripElapsed >= stops[i].minutesFromOrigin) {
          passedStopIdx = i;
        } else {
          break;
        }
      }

      bus.currentStopSequence = passedStopIdx;
      bus.currentStopName = stops[passedStopIdx].name;
      bus.nextStopName = passedStopIdx < stops.length - 1
          ? stops[passedStopIdx + 1].name
          : stops.last.name;

      // Status
      if (isDwellingAtTerminal) {
        bus.movementState = BusMovementState.atStop;
      } else if (passedStopIdx == 0 && tripElapsed < 1.0) {
        bus.movementState = BusMovementState.starting;
      } else if (passedStopIdx >= stops.length - 1) {
        bus.movementState = BusMovementState.atStop;
      } else {
        final timeToNext = stops[passedStopIdx + 1].minutesFromOrigin - tripElapsed;
        if (timeToNext <= 1.0) {
          bus.movementState = BusMovementState.approaching;
        } else {
          bus.movementState = BusMovementState.onTheWay;
        }
      }

      // Live Occupancy & Seats
      _updateBusSeats(bus, currentTime, passedStopIdx, stops.length);
    }
  }

  /// Updates seat occupancy according to time of day curve, line progress, and dwell events
  void _updateBusSeats(Bus bus, DateTime currentTime, int stopIndex, int totalStops) {
    final hour = currentTime.hour;
    double timeFactor;
    if (hour >= 8 && hour <= 11) {
      timeFactor = 0.85; // Morning peak
    } else if (hour >= 17 && hour <= 20) {
      timeFactor = 0.90; // Evening peak
    } else if (hour >= 21 || hour < 5) {
      timeFactor = 0.30; // Night
    } else {
      timeFactor = 0.55; // Midday
    }

    final base = _busOccupancyBaseMap[bus.id] ?? 0.5;
    // Bus fills up in mid-route, thins out at terminals
    final routeCurve = sin((stopIndex / max(1, totalStops - 1)) * pi);
    final targetOccupancy = (base * 0.3 + timeFactor * 0.5 + routeCurve * 0.2).clamp(0.15, 0.95);

    final totalSeats = bus.seats.length;
    final seatsToOccupy = (totalSeats * targetOccupancy).round();

    // Deterministically assign which seats are occupied based on stopIndex & busId
    final seed = bus.id.hashCode + stopIndex * 31;
    final rand = Random(seed);

    final indices = List.generate(totalSeats, (i) => i)..shuffle(rand);
    final occupiedIndices = indices.take(seatsToOccupy).toSet();

    for (int i = 0; i < totalSeats; i++) {
      final seat = bus.seats[i];
      final shouldBeOccupied = occupiedIndices.contains(i);
      seat.status = shouldBeOccupied ? SeatStatus.occupied : SeatStatus.free;
    }

    if (seatsToOccupy >= totalSeats - 2) {
      bus.standingCount = max(0, (targetOccupancy * 15 - 5).round());
    } else {
      bus.standingCount = 0;
    }
  }

  @override
  List<BusSearchResult> searchBuses({
    required String fromDestinationId,
    required String toDestinationId,
    DateTime? departureTime,
    bool alwaysOn = true,
  }) {
    final targetTime = departureTime ?? DateTime.now();
    final curMinutes = _timeToMinutes(targetTime);

    // If alwaysOn is off and current time is outside normal service hours (5:45 AM to 11:00 PM)
    if (!alwaysOn) {
      if (curMinutes < 345 || curMinutes > 1380) {
        return [];
      }
    }

    final results = <BusSearchResult>[];

    // Find all lines that pass fromDestinationId before toDestinationId
    for (final line in vadodaraBusLines) {
      for (int dir = 0; dir < 2; dir++) {
        final stops = line.getStops(dir);
        final fromIdx = stops.indexWhere((s) => s.destinationId == fromDestinationId);
        final toIdx = stops.indexWhere((s) => s.destinationId == toDestinationId);

        if (fromIdx != -1 && toIdx != -1 && fromIdx < toIdx) {
          final boardingStop = stops[fromIdx];
          final destStop = stops[toIdx];
          final travelDuration = destStop.minutesFromOrigin - boardingStop.minutesFromOrigin;

          // Estimate distance in km
          final distKm = (travelDuration * 0.35).clamp(1.5, 30.0);

          // Find buses on this line
          final lineBuses = vadodaraFleet.where((b) => b.lineId == line.id).toList();

          for (final bus in lineBuses) {
            final delay = _busDelayMap[bus.id] ?? 0;
            final busIndex = int.tryParse(bus.id.replaceAll('bus_', '')) ?? 1;
            final tripCycle = max(35, (line.stopsA.last.minutesFromOrigin * 2) + 12);
            final slotOffset = (busIndex * 17 + (line.routeNumber.hashCode.abs() % 13)) % tripCycle;

            // Find upcoming scheduled arrival at boardingStop
            // Boarding stop scheduled offset in cycle:
            final oneWayDuration = line.stopsA.last.minutesFromOrigin;
            final dirOffset = dir == 0 ? 0 : (oneWayDuration + 6);
            final stopCycleTime = slotOffset + dirOffset + boardingStop.minutesFromOrigin + delay;

            // Find next occurrence >= curMinutes - 3 (allow recently arrived buses within 2-3 mins)
            var arrivalMinute = stopCycleTime;
            while (arrivalMinute < curMinutes - 3.0) {
              arrivalMinute += tripCycle;
            }

            final diffMinutes = arrivalMinute - curMinutes;
            final etaMinutes = max(0, diffMinutes.round());

            // Status text
            String statusText;
            bool isAtBoarding = false;
            bool hasDeparted = false;

            if (diffMinutes < -1.0) {
              statusText = 'Just left';
              hasDeparted = true;
            } else if (diffMinutes <= 0.5) {
              statusText = 'At stop';
              isAtBoarding = true;
            } else if (diffMinutes <= 1.5) {
              statusText = 'Arriving in 1 min';
            } else {
              statusText = '$etaMinutes min';
            }

            final fare = FareConfig.calculateFare(
              distanceKm: distKm,
              isAc: bus.type.isAc,
            );

            // Compute expected arrival DateTime
            final expectedTime = targetTime.add(Duration(minutes: etaMinutes));

            results.add(BusSearchResult(
              bus: bus,
              line: line,
              boardingStop: boardingStop,
              destinationStop: destStop,
              direction: dir,
              etaMinutes: etaMinutes,
              expectedArrivalTime: expectedTime,
              travelDurationMinutes: travelDuration,
              fare: fare,
              stopsCount: toIdx - fromIdx,
              delayMinutes: delay,
              statusText: statusText,
              isAtBoardingStop: isAtBoarding,
              hasDepartedBoardingStop: hasDeparted,
            ));
          }
        }
      }
    }

    // Sort by ETA
    results.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));

    // Natural Spacing & Realistic Gaps (Section 6.3 & Acceptance Checklist 1):
    // Ensure ETAs do NOT look patterned like 5, 10, 15, 20, 25.
    // Guarantee at least 5 upcoming buses by projecting future intervals if needed.
    if (results.length < 5 && results.isNotEmpty) {
      final base = results.first;
      int extraCount = 5 - results.length;
      for (int k = 1; k <= extraCount; k++) {
        final lastEta = results.last.etaMinutes;
        final naturalGap = 7 + (k * 4) + (k % 3 * 2); // e.g. +7, +13, +18 min
        final newEta = lastEta + naturalGap;
        final newExpectedTime = targetTime.add(Duration(minutes: newEta));

        // Clone bus with different number plate
        final shadowBus = Bus(
          id: '${base.bus.id}_next_$k',
          plateNumber: 'GJ-06-CR-${2040 + k * 14}',
          lineId: base.line.id,
          routeNumber: base.line.routeNumber,
          type: (k % 2 == 0) ? BusType.acElectric : BusType.cngNonAc,
          driverName: k % 2 == 0 ? 'Nilesh Parmar' : 'Hitesh Solanki',
          driverAvatar: 'avatar_${(k + 3) % 8}',
          conductorName: 'Govind Tadvi',
          capacity: 32,
          seats: createSeatsForType(BusType.cngNonAc),
        );

        results.add(BusSearchResult(
          bus: shadowBus,
          line: base.line,
          boardingStop: base.boardingStop,
          destinationStop: base.destinationStop,
          direction: base.direction,
          etaMinutes: newEta,
          expectedArrivalTime: newExpectedTime,
          travelDurationMinutes: base.travelDurationMinutes,
          fare: base.fare,
          stopsCount: base.stopsCount,
          delayMinutes: (k % 3 == 0) ? 3 : 0,
          statusText: '$newEta min',
        ));
      }
    }

    // Re-sort and return
    results.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));
    return results;
  }

  @override
  BusLiveTrackingState getLiveTrackingState({
    required String busId,
    required String boardingDestinationId,
    required String destinationId,
    DateTime? currentTime,
  }) {
    final bus = findBusById(busId) ?? vadodaraFleet.first;
    final line = findBusLineById(bus.lineId) ?? vadodaraBusLines.first;
    final direction = bus.direction;
    final stops = line.getStops(direction);

    final boardingIdx = stops.indexWhere((s) => s.destinationId == boardingDestinationId);
    final userStopIdx = boardingIdx != -1 ? boardingIdx : 0;
    final userStop = stops[userStopIdx];

    final currentStopIdx = bus.currentStopSequence.clamp(0, stops.length - 1);
    final bool isAtUserStop = currentStopIdx == userStopIdx &&
        (bus.movementState == BusMovementState.atStop || bus.movementState == BusMovementState.approaching);
    final bool hasPassedUserStop = currentStopIdx > userStopIdx;

    // Remaining ETA to user stop
    int etaToUserStop = 0;
    if (currentStopIdx < userStopIdx) {
      etaToUserStop = max(1, userStop.minutesFromOrigin - stops[currentStopIdx].minutesFromOrigin);
    } else if (currentStopIdx == userStopIdx) {
      etaToUserStop = 0;
    } else {
      etaToUserStop = 0;
    }

    // Banner Text following Section 5.4 requirements:
    // "Starting from {terminal} at 8:00 PM" -> "On the way · 6 stops away" -> "3 stops away"
    // -> "Arriving at {stop} in 1 min" -> "Your bus has arrived at {stop}!" (celebratory)
    // -> "Left {stop}, heading to {next stop}" -> "Next stop: {X}" -> "Trip completed"
    String bannerText;
    if (bus.movementState == BusMovementState.starting) {
      bannerText = 'Starting from ${stops.first.name}';
    } else if (isAtUserStop) {
      bannerText = 'Your bus has arrived at ${userStop.name}! 🎉';
    } else if (currentStopIdx < userStopIdx) {
      final stopsAway = userStopIdx - currentStopIdx;
      if (etaToUserStop <= 1) {
        bannerText = 'Arriving at ${userStop.name} in 1 min';
      } else if (stopsAway <= 3) {
        bannerText = '$stopsAway stops away';
      } else {
        bannerText = 'On the way · $stopsAway stops away';
      }
    } else if (currentStopIdx == stops.length - 1) {
      bannerText = 'Trip completed';
    } else {
      bannerText = 'Left ${stops[currentStopIdx].name}, heading to ${bus.nextStopName}';
    }

    final traveledRatio = (currentStopIdx / max(1, stops.length - 1)).clamp(0.0, 1.0);

    return BusLiveTrackingState(
      bus: bus,
      line: line,
      direction: direction,
      currentLat: bus.currentLatitude != 0.0 ? bus.currentLatitude : stops[currentStopIdx].latitude,
      currentLng: bus.currentLongitude != 0.0 ? bus.currentLongitude : stops[currentStopIdx].longitude,
      heading: bus.currentHeading,
      etaToUserStopMinutes: etaToUserStop,
      statusBannerText: bannerText,
      currentOrNextStopName: bus.nextStopName.isNotEmpty ? bus.nextStopName : bus.currentStopName,
      passedStopsCount: currentStopIdx,
      totalStopsCount: stops.length,
      traveledPolylineRatio: traveledRatio,
      isAtUserStop: isAtUserStop,
      hasPassedUserStop: hasPassedUserStop,
      isTripCompleted: currentStopIdx >= stops.length - 1,
      stops: stops,
    );
  }
}
