class SavedPlace {
  final String label; // "Home", "Work", "College"
  final String destinationId;
  final String destinationName;

  SavedPlace({
    required this.label,
    required this.destinationId,
    required this.destinationName,
  });

  Map<String, dynamic> toJson() => {
    'label': label,
    'destinationId': destinationId,
    'destinationName': destinationName,
  };

  factory SavedPlace.fromJson(Map<String, dynamic> json) => SavedPlace(
    label: json['label'] as String,
    destinationId: json['destinationId'] as String,
    destinationName: json['destinationName'] as String,
  );
}

class UserProfile {
  String name;
  String phone;
  int avatarColorValue;
  List<SavedPlace> savedPlaces;
  List<String> favouriteRouteNumbers;
  bool alwaysOnService;
  int alertTimingMinutes; // 0 (when it arrives), 2 (2 min before), 5 (5 min before)
  bool arrivalAlertsEnabled;
  bool ticketPassAlertsEnabled;

  UserProfile({
    this.name = 'Priya Shah',
    this.phone = '+91 98250 12345',
    this.avatarColorValue = 0xFFFFCC33,
    List<SavedPlace>? savedPlaces,
    List<String>? favouriteRouteNumbers,
    this.alwaysOnService = true,
    this.alertTimingMinutes = 2,
    this.arrivalAlertsEnabled = true,
    this.ticketPassAlertsEnabled = true,
  }) : savedPlaces = savedPlaces ?? [
         SavedPlace(label: 'Home', destinationId: 'manjalpur', destinationName: 'Manjalpur'),
         SavedPlace(label: 'Work/College', destinationId: 'ms_university', destinationName: 'MS University'),
       ],
       favouriteRouteNumbers = favouriteRouteNumbers ?? ['27', '4A', '12', '31'];

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'avatarColorValue': avatarColorValue,
    'savedPlaces': savedPlaces.map((e) => e.toJson()).toList(),
    'favouriteRouteNumbers': favouriteRouteNumbers,
    'alwaysOnService': alwaysOnService,
    'alertTimingMinutes': alertTimingMinutes,
    'arrivalAlertsEnabled': arrivalAlertsEnabled,
    'ticketPassAlertsEnabled': ticketPassAlertsEnabled,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String? ?? 'Priya Shah',
    phone: json['phone'] as String? ?? '+91 98250 12345',
    avatarColorValue: json['avatarColorValue'] as int? ?? 0xFFFFCC33,
    savedPlaces: (json['savedPlaces'] as List<dynamic>?)
        ?.map((e) => SavedPlace.fromJson(e as Map<String, dynamic>))
        .toList(),
    favouriteRouteNumbers: (json['favouriteRouteNumbers'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    alwaysOnService: json['alwaysOnService'] as bool? ?? true,
    alertTimingMinutes: json['alertTimingMinutes'] as int? ?? 2,
    arrivalAlertsEnabled: json['arrivalAlertsEnabled'] as bool? ?? true,
    ticketPassAlertsEnabled: json['ticketPassAlertsEnabled'] as bool? ?? true,
  );
}
