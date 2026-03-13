import 'geocoding_result.dart';

class City {
  final String id;
  final String name;
  final String country;
  final String? state;
  final double lat;
  final double lon;
  final bool isHome;

  const City({
    required this.id,
    required this.name,
    required this.country,
    this.state,
    required this.lat,
    required this.lon,
    this.isHome = false,
  });

  String get displayName {
    if (state != null && state!.isNotEmpty) {
      return '$name, $state, $country';
    }
    return '$name, $country';
  }

  City copyWith({
    String? id,
    String? name,
    String? country,
    String? state,
    double? lat,
    double? lon,
    bool? isHome,
  }) {
    return City(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      state: state ?? this.state,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      isHome: isHome ?? this.isHome,
    );
  }
}

extension GeocodingResultToCity on GeocodingResult {
  City toCity() {
    return City(
      id: id,
      name: name,
      country: country,
      lat: lat,
      lon: lon,
    );
  }
}