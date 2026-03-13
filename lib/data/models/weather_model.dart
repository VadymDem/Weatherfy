import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/core/extensions/string_extensions.dart';

class WeatherModel extends Weather {
  const WeatherModel({
    required super.temp,
    required super.description,
    required super.iconCode,
    required super.feelsLike,
    required super.windSpeed,
    required super.humidity,
    required super.pressure,
    required super.visibility,
    required super.cloudiness,
    super.precipitation,
    required super.sunrise,
    required super.sunset,
    required super.fetchedAt,
    required super.rawTimezoneOffsetSeconds,
  });

  /// Парсинг ответа от OpenWeatherMap напрямую (устаревший путь, оставлен для совместимости)
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weatherList = json['weather'] as List;
    final wind = json['wind'] as Map<String, dynamic>;
    final clouds = json['clouds'] as Map<String, dynamic>;
    final sys = json['sys'] as Map<String, dynamic>;

    final timezoneOffset = json['timezone'] as int? ?? 0;
    final fetchedAt = DateTime.now();

    double? precipitation;
    if (json['rain'] != null) {
      final rain = json['rain'] as Map<String, dynamic>;
      precipitation = (rain['1h'] as num?)?.toDouble() ?? 0.0;
    } else if (json['snow'] != null) {
      final snow = json['snow'] as Map<String, dynamic>;
      precipitation = (snow['1h'] as num?)?.toDouble() ?? 0.0;
    }

    return WeatherModel(
      temp: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: main['humidity'] as int,
      pressure: (main['pressure'] as num).toInt(),
      description: (weatherList[0]['description'] as String).capitalize(),
      iconCode: weatherList[0]['icon'] as String,
      windSpeed: (wind['speed'] as num).toDouble(),
      visibility: (json['visibility'] as num?)?.toInt() ?? 10000,
      cloudiness: clouds['all'] as int? ?? 0,
      precipitation: precipitation,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
          (sys['sunrise'] as int) * 1000,
          isUtc: true),
      sunset: DateTime.fromMillisecondsSinceEpoch(
          (sys['sunset'] as int) * 1000,
          isUtc: true),
      fetchedAt: fetchedAt,
      rawTimezoneOffsetSeconds: timezoneOffset,
    );
  }

  /// Парсинг ответа от нашего бэкенда (/weather)
  factory WeatherModel.fromBackendJson(Map<String, dynamic> json) {
    return WeatherModel(
      temp: (json['temp'] as num).toDouble(),
      feelsLike: (json['feels_like'] as num).toDouble(),
      humidity: (json['humidity'] as num).toInt(),
      pressure: 0, // бэкенд пока не возвращает pressure
      description: (json['description'] as String).capitalize(),
      iconCode: json['icon'] as String,
      windSpeed: (json['wind_speed'] as num).toDouble(),
      visibility: 10000, // бэкенд пока не возвращает visibility
      cloudiness: (json['cloudiness'] as num).toInt(),
      precipitation: null,
      sunrise: DateTime.parse(json['sunrise'] as String),
      sunset: DateTime.parse(json['sunset'] as String),
      fetchedAt: DateTime.now(),
      rawTimezoneOffsetSeconds: 0,
    );
  }
}