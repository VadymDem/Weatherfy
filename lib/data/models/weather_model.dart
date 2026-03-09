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

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weatherList = json['weather'] as List;
    final wind = json['wind'] as Map<String, dynamic>;
    final clouds = json['clouds'] as Map<String, dynamic>;
    final sys = json['sys'] as Map<String, dynamic>;

    final timezoneOffset = json['timezone'] as int? ?? 0;

    // ✅ КРИТИЧНО: Используем ТЕКУЩЕЕ время запроса, а НЕ серверное 'dt'
    // Серверное 'dt' может быть устаревшим на 5-10 минут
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
      sunrise: DateTime.fromMillisecondsSinceEpoch((sys['sunrise'] as int) * 1000, isUtc: true),
      sunset: DateTime.fromMillisecondsSinceEpoch((sys['sunset'] as int) * 1000, isUtc: true),
      fetchedAt: fetchedAt, // ✅ Всегда текущее время!
      rawTimezoneOffsetSeconds: timezoneOffset,
    );
  }
}