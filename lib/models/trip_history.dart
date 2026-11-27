enum TripPaymentType {
  ticket,
  pass,
}

class TripHistoryItem {
  final String id;
  final String routeNumber;
  final String lineId;
  final String fromStop;
  final String toStop;
  final String busPlateNumber;
  final DateTime timestamp;
  final TripPaymentType paymentType;
  final int farePaid; // 0 if pass
  final bool isAc;

  TripHistoryItem({
    required this.id,
    required this.routeNumber,
    required this.lineId,
    required this.fromStop,
    required this.toStop,
    required this.busPlateNumber,
    required this.timestamp,
    required this.paymentType,
    required this.farePaid,
    required this.isAc,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'routeNumber': routeNumber,
    'lineId': lineId,
    'fromStop': fromStop,
    'toStop': toStop,
    'busPlateNumber': busPlateNumber,
    'timestamp': timestamp.toIso8601String(),
    'paymentType': paymentType.index,
    'farePaid': farePaid,
    'isAc': isAc,
  };

  factory TripHistoryItem.fromJson(Map<String, dynamic> json) => TripHistoryItem(
    id: json['id'] as String,
    routeNumber: json['routeNumber'] as String,
    lineId: json['lineId'] as String,
    fromStop: json['fromStop'] as String,
    toStop: json['toStop'] as String,
    busPlateNumber: json['busPlateNumber'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    paymentType: TripPaymentType.values[json['paymentType'] as int],
    farePaid: json['farePaid'] as int,
    isAc: json['isAc'] as bool,
  );
}
