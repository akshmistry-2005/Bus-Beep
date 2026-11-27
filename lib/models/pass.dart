enum PassStatus {
  active,
  expired,
}

class BusPass {
  final String id; // e.g. VBP-2026-91823
  final String passengerName;
  final String phoneNumber;
  final String fromDestination;
  final String toDestination;
  final bool isAc;
  final int durationDays;
  final DateTime startDate;
  final DateTime endDate;
  final bool isStudent;
  final String? studentInstitute;
  final int pricePaid;
  final String qrData;
  PassStatus status;

  BusPass({
    required this.id,
    required this.passengerName,
    required this.phoneNumber,
    required this.fromDestination,
    required this.toDestination,
    required this.isAc,
    required this.durationDays,
    required this.startDate,
    required this.endDate,
    required this.isStudent,
    this.studentInstitute,
    required this.pricePaid,
    required this.qrData,
    this.status = PassStatus.active,
  });

  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays + 1;
  }

  double get progressRatio {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 1.0;
    if (now.isAfter(endDate)) return 0.0;
    final total = endDate.difference(startDate).inSeconds;
    final remaining = endDate.difference(now).inSeconds;
    return (remaining / total).clamp(0.0, 1.0);
  }

  bool get isExpiringSoon => daysRemaining <= 3 && daysRemaining > 0;
  bool get isCurrentlyValid {
    final now = DateTime.now();
    return now.isAfter(startDate.subtract(const Duration(minutes: 1))) &&
           now.isBefore(endDate.add(const Duration(days: 1)));
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'passengerName': passengerName,
    'phoneNumber': phoneNumber,
    'fromDestination': fromDestination,
    'toDestination': toDestination,
    'isAc': isAc,
    'durationDays': durationDays,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'isStudent': isStudent,
    'studentInstitute': studentInstitute,
    'pricePaid': pricePaid,
    'qrData': qrData,
    'status': status.index,
  };

  factory BusPass.fromJson(Map<String, dynamic> json) => BusPass(
    id: json['id'] as String,
    passengerName: json['passengerName'] as String,
    phoneNumber: json['phoneNumber'] as String,
    fromDestination: json['fromDestination'] as String,
    toDestination: json['toDestination'] as String,
    isAc: json['isAc'] as bool,
    durationDays: json['durationDays'] as int,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    isStudent: json['isStudent'] as bool,
    studentInstitute: json['studentInstitute'] as String?,
    pricePaid: json['pricePaid'] as int,
    qrData: json['qrData'] as String,
    status: PassStatus.values[json['status'] as int],
  );
}
