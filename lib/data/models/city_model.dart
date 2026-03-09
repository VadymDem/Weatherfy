import 'package:weatherfy/domain/entities/city.dart';

class CityModel extends City {
  const CityModel({
    required super.id,
    required super.name,
    required super.country,
    required super.lat,
    required super.lon,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      country: json['country'] as String,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  static List<CityModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((e) => CityModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}