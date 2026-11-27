class Destination {
  final String id;
  final String name;
  final String gujaratiName;
  final double latitude;
  final double longitude;
  final List<String> alternateSpellings;
  final List<String> stops;

  const Destination({
    required this.id,
    required this.name,
    required this.gujaratiName,
    required this.latitude,
    required this.longitude,
    required this.alternateSpellings,
    required this.stops,
  });

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (name.toLowerCase().contains(q)) return true;
    if (gujaratiName.contains(query.trim())) return true;
    for (final alt in alternateSpellings) {
      if (alt.toLowerCase().contains(q)) return true;
    }
    for (final stop in stops) {
      if (stop.toLowerCase().contains(q)) return true;
    }
    return false;
  }
}
