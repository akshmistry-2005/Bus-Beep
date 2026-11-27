class BusStop {
  final String id;
  final String name;
  final String gujaratiName;
  final String destinationId;
  final double latitude;
  final double longitude;
  final int stopSequence;
  final int minutesFromOrigin;

  const BusStop({
    required this.id,
    required this.name,
    required this.gujaratiName,
    required this.destinationId,
    required this.latitude,
    required this.longitude,
    required this.stopSequence,
    required this.minutesFromOrigin,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'gujaratiName': gujaratiName,
    'destinationId': destinationId,
    'latitude': latitude,
    'longitude': longitude,
    'stopSequence': stopSequence,
    'minutesFromOrigin': minutesFromOrigin,
  };

  factory BusStop.fromJson(Map<String, dynamic> json) => BusStop(
    id: json['id'] as String,
    name: json['name'] as String,
    gujaratiName: json['gujaratiName'] as String,
    destinationId: json['destinationId'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    stopSequence: json['stopSequence'] as int,
    minutesFromOrigin: json['minutesFromOrigin'] as int,
  );
}
