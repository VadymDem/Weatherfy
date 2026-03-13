import 'package:weatherfy/domain/entities/city.dart';

class CityModel extends City {
  const CityModel({
    required super.id,
    required super.name,
    required super.country,
    super.state,
    required super.lat,
    required super.lon,
    super.isHome = false,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      country: json['country'] as String,
      state: json['state'] as String?,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      isHome: json['isHome'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      if (state != null) 'state': state,
      'lat': lat,
      'lon': lon,
      'isHome': isHome,
    };
  }

  static List<CityModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => CityModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  CityModel copyWithModel({
    String? id,
    String? name,
    String? country,
    String? state,
    double? lat,
    double? lon,
    bool? isHome,
  }) {
    return CityModel(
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