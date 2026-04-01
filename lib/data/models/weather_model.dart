import 'package:weatherfy/domain/entities/weather.dart';

class WeatherModel extends Weather {
  const WeatherModel({
    required super.temp,
    required super.tempMin,
    required super.tempMax,
    required super.description,
    required super.iconCode,
    required super.feelsLike,
    required super.windSpeed,
    required super.humidity,
    required super.pressure,
    required super.cloudiness,
    required super.precipitation,
    required super.weatherCode,
    required super.isDay,
    required super.sunrise,
    required super.sunset,
    required super.fetchedAt,
    required super.rawTimezoneOffsetSeconds,
    super.hourly,
    super.daily,
  });

  factory WeatherModel.fromBackendJson(Map<String, dynamic> json) {
    final hourlyList = (json['hourly'] as List? ?? [])
        .map((e) => HourlyForecast.fromJson(e as Map<String, dynamic>))
        .toList();
    final dailyList = (json['daily'] as List? ?? [])
        .map((e) => DailyForecast.fromJson(e as Map<String, dynamic>))
        .toList();

    return WeatherModel(
      temp: (json['temp'] as num).toDouble(),
      tempMin: (json['temp_min'] as num).toDouble(),
      tempMax: (json['temp_max'] as num).toDouble(),
      description: json['description'] as String,
      iconCode: json['icon'] as String,
      feelsLike: (json['feels_like'] as num).toDouble(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      humidity: (json['humidity'] as num).toInt(),
      pressure: (json['pressure'] as num).toInt(),
      cloudiness: (json['cloudiness'] as num).toInt(),
      precipitation: (json['precipitation'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      isDay: json['is_day'] as bool,
      sunrise: DateTime.parse(json['sunrise'] as String),
      sunset: DateTime.parse(json['sunset'] as String),
      fetchedAt: DateTime.now(),
      rawTimezoneOffsetSeconds: (json['timezone_offset_seconds'] as num).toInt(),
      hourly: hourlyList,
      daily: dailyList,
    );
  }
}