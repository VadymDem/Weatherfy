import 'geocoding_result.dart';

class City {
  final String id;
  final String name;
  final String country;
  final String? state; // добавить
  final double lat;
  final double lon;

  const City({
    required this.id,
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
}

extension GeocodingResultToCity on GeocodingResult {
  City toCity() {
    return City(
      id: id, // используем ID с координатами
      name: name,
      country: country,
      lat: lat,
      lon: lon,
    );
  }
}