import 'package:weatherfy/domain/entities/geocoding_result.dart';

class GeocodingResultModel extends GeocodingResult {
  const GeocodingResultModel({
    required super.name,
    required super.country,
    super.state,
    required super.lat,
    required super.lon,
  });

  /// Парсинг ответа от OpenWeatherMap Geocoding API (устаревший, не используется)
  factory GeocodingResultModel.fromJson(Map<String, dynamic> json) {
    return GeocodingResultModel(
      name: json['name'] as String,
      country: json['country'] as String,
      state: json['state'] as String?,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  static List<GeocodingResultModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => GeocodingResultModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Парсинг ответа от Nominatim (OpenStreetMap)
  /// Пример поля display_name: "Berlin, Germany"
  /// address.city / address.town / address.village — название
  /// address.country — страна
  /// address.state — регион
  factory GeocodingResultModel.fromNominatimJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? {};

    // Nominatim может вернуть city, town, village или municipality
    final name = (address['city']
        ?? address['town']
        ?? address['village']
        ?? address['municipality']
        ?? address['county']
        ?? json['name']
        ?? '') as String;

    final country = (address['country'] ?? '') as String;
    final state = address['state'] as String?;

    return GeocodingResultModel(
      name: name,
      country: country,
      state: state,
      lat: double.parse(json['lat'] as String),
      lon: double.parse(json['lon'] as String),
    );
  }

  static List<GeocodingResultModel> fromNominatimList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => GeocodingResultModel.fromNominatimJson(e as Map<String, dynamic>))
        .where((r) => r.name.isNotEmpty && r.country.isNotEmpty)
        .toList();
  }
}