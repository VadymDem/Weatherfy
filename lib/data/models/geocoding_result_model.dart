import 'package:weatherfy/domain/entities/geocoding_result.dart';

class GeocodingResultModel extends GeocodingResult {
  const GeocodingResultModel({
    required super.name,
    required super.country,
    super.state,
    required super.lat,
    required super.lon,
  });

  factory GeocodingResultModel.fromJson(Map<String, dynamic> json) {
    return GeocodingResultModel(
      name: json['name'] as String,
      country: json['country'] as String,
      state: json['state'] as String?, // добавляем state из API
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  static List<GeocodingResultModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => GeocodingResultModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}