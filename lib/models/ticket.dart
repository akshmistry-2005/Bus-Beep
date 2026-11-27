enum TicketStatus {
  active,
  completed,
  expired,
}

class Ticket {
  final String id; // e.g. VBB-2026-1123-48210
  final String passengerName;
  final String fromStop;
  final String toStop;
  final String routeNumber;
  final String lineId;
  final String busPlateNumber;
  final String busId;
  final bool isAc;
  final int passengerCount;
  final int farePaid;
  final DateTime issuedAt;
  final String barcodeData;
  final String qrData;
  TicketStatus status;

  Ticket({
    required this.id,
    required this.passengerName,
    required this.fromStop,
    required this.toStop,
    required this.routeNumber,
    required this.lineId,
    required this.busPlateNumber,
    required this.busId,
    required this.isAc,
    required this.passengerCount,
    required this.farePaid,
    required this.issuedAt,
    required this.barcodeData,
    required this.qrData,
    this.status = TicketStatus.active,
  });

  String get seatText => 'No seat – first come, first served';

  Map<String, dynamic> toJson() => {
    'id': id,
    'passengerName': passengerName,
    'fromStop': fromStop,
    'toStop': toStop,
    'routeNumber': routeNumber,
    'lineId': lineId,
    'busPlateNumber': busPlateNumber,
    'busId': busId,
    'isAc': isAc,
    'passengerCount': passengerCount,
    'farePaid': farePaid,
    'issuedAt': issuedAt.toIso8601String(),
    'barcodeData': barcodeData,
    'qrData': qrData,
    'status': status.index,
  };

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    id: json['id'] as String,
    passengerName: json['passengerName'] as String,
    fromStop: json['fromStop'] as String,
    toStop: json['toStop'] as String,
    routeNumber: json['routeNumber'] as String,
    lineId: json['lineId'] as String,
    busPlateNumber: json['busPlateNumber'] as String,
    busId: json['busId'] as String,
    isAc: json['isAc'] as bool,
    passengerCount: json['passengerCount'] as int,
    farePaid: json['farePaid'] as int,
    issuedAt: DateTime.parse(json['issuedAt'] as String),
    barcodeData: json['barcodeData'] as String,
    qrData: json['qrData'] as String,
    status: TicketStatus.values[json['status'] as int],
  );
}
