class GeocodingResult {
  final String name;
  final String country;
  final String? state;
  final double lat;
  final double lon;

  const GeocodingResult({
    required this.name,
    required this.country,
    this.state,
    required this.lat,
    required this.lon,
  });

  String get displayName {
    if (state != null && state!.isNotEmpty) {
      return '$name, $state, $country';
    }
    return '$name, $country';
  }

  // Генерируем уникальный ID на основе координат
  String get id => '${name}_${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}';
}