import 'seat.dart';

enum BusType {
  acElectric,
  cngNonAc,
  dieselNonAc,
}

extension BusTypeExt on BusType {
  bool get isAc => this == BusType.acElectric;
  String get displayName {
    switch (this) {
      case BusType.acElectric:
        return 'AC Electric';
      case BusType.cngNonAc:
        return 'CNG Non-AC';
      case BusType.dieselNonAc:
        return 'City Non-AC';
    }
  }

  String get shortTag {
    switch (this) {
      case BusType.acElectric:
        return 'AC • EV';
      case BusType.cngNonAc:
        return 'Non-AC • CNG';
      case BusType.dieselNonAc:
        return 'Non-AC';
    }
  }
}

enum BusMovementState {
  scheduled,
  starting,
  onTheWay,
  approaching,
  atStop,
  departed,
  terminated,
}

class Bus {
  final String id;
  final String plateNumber;
  final String lineId;
  final String routeNumber;
  final BusType type;
  final String driverName;
  final String driverAvatar;
  final String conductorName;
  final int capacity;
  final List<Seat> seats;

  // Live state computed by simulation
  double currentLatitude;
  double currentLongitude;
  double currentHeading; // in degrees 0-360
  int direction; // 0 for A->B, 1 for B->A
  BusMovementState movementState;
  int currentStopSequence;
  String currentStopName;
  String nextStopName;
  int delayMinutes;
  int standingCount;
  int tripStartTimeMinutes; // Minutes from midnight for today's trip start
  int tripDurationMinutes;

  Bus({
    required this.id,
    required this.plateNumber,
    required this.lineId,
    required this.routeNumber,
    required this.type,
    required this.driverName,
    required this.driverAvatar,
    required this.conductorName,
    required this.capacity,
    required this.seats,
    this.currentLatitude = 0.0,
    this.currentLongitude = 0.0,
    this.currentHeading = 0.0,
    this.direction = 0,
    this.movementState = BusMovementState.scheduled,
    this.currentStopSequence = 0,
    this.currentStopName = '',
    this.nextStopName = '',
    this.delayMinutes = 0,
    this.standingCount = 0,
    this.tripStartTimeMinutes = 0,
    this.tripDurationMinutes = 40,
  });

  int get freeSeatsCount => seats.where((s) => s.isFree).length;
  int get occupiedSeatsCount => seats.where((s) => s.isOccupied).length;
  int get womenReservedFreeCount => seats.where((s) => s.category == SeatCategory.women && s.isFree).length;
  int get accessibleFreeCount => seats.where((s) => s.category == SeatCategory.accessible && s.isFree).length;

  String get crowdLabel {
    final free = freeSeatsCount;
    if (free > 12) return 'Plenty of seats';
    if (free > 4) return 'Filling up';
    if (free > 0) return 'Almost full';
    return 'Standing only';
  }

  double get crowdFactor {
    final total = seats.length;
    if (total == 0) return 0.5;
    return (occupiedSeatsCount + (standingCount > 0 ? standingCount * 0.5 : 0)) / (total + 10);
  }
}
