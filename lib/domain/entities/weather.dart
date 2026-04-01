import 'package:flutter/material.dart';
import 'package:weather_icons/weather_icons.dart';

// ─── WMO icon helper ──────────────────────────────────────────────────────────

IconData weatherIcon(String iconCode) {
  switch (iconCode) {
    case 'clear_day':           return WeatherIcons.day_sunny;
    case 'clear_night':         return WeatherIcons.night_clear;
    case 'partly_cloudy_day':   return WeatherIcons.day_cloudy;
    case 'partly_cloudy_night': return WeatherIcons.night_alt_cloudy;
    case 'cloudy':              return WeatherIcons.cloudy;
    case 'fog':                 return WeatherIcons.fog;
    case 'drizzle':             return WeatherIcons.sprinkle;
    case 'rain':                return WeatherIcons.rain;
    case 'snow':                return WeatherIcons.snow;
    case 'thunderstorm':        return WeatherIcons.thunderstorm;
    default:                    return WeatherIcons.cloud;
  }
}

// ─── Hourly Forecast ──────────────────────────────────────────────────────────

class HourlyForecast {
  final DateTime time;
  final double temp;
  final double apparentTemp;
  final int precipitationProbability;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;
  final bool isDay;
  final String iconCode;
  final String description;

  const HourlyForecast({
    required this.time,
    required this.temp,
    required this.apparentTemp,
    required this.precipitationProbability,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.isDay,
    required this.iconCode,
    required this.description,
  });

  IconData get icon => weatherIcon(iconCode);

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'temp': temp,
    'apparent_temp': apparentTemp,
    'precip_prob': precipitationProbability,
    'precipitation': precipitation,
    'weather_code': weatherCode,
    'wind_speed': windSpeed,
    'is_day': isDay,
    'icon_code': iconCode,
    'description': description,
  };

  factory HourlyForecast.fromJson(Map<String, dynamic> j) => HourlyForecast(
    time: DateTime.parse(j['time'] as String),
    temp: (j['temp'] as num).toDouble(),
    apparentTemp: (j['apparent_temp'] as num).toDouble(),
    precipitationProbability: (j['precip_prob'] as num).toInt(),
    precipitation: (j['precipitation'] as num).toDouble(),
    weatherCode: (j['weather_code'] as num).toInt(),
    windSpeed: (j['wind_speed'] as num).toDouble(),
    isDay: j['is_day'] as bool,
    iconCode: j['icon_code'] as String? ?? 'cloudy',
    description: j['description'] as String? ?? '',
  );
}

// ─── Daily Forecast ───────────────────────────────────────────────────────────

class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
  final DateTime sunrise;
  final DateTime sunset;
  final double precipitationSum;
  final double windSpeedMax;
  final String iconCode;
  final String description;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    required this.sunrise,
    required this.sunset,
    required this.precipitationSum,
    required this.windSpeedMax,
    required this.iconCode,
    required this.description,
  });

  IconData get icon => weatherIcon(iconCode);

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'weather_code': weatherCode,
    'temp_max': tempMax,
    'temp_min': tempMin,
    'sunrise': sunrise.toIso8601String(),
    'sunset': sunset.toIso8601String(),
    'precip_sum': precipitationSum,
    'wind_max': windSpeedMax,
    'icon_code': iconCode,
    'description': description,
  };

  factory DailyForecast.fromJson(Map<String, dynamic> j) => DailyForecast(
    date: DateTime.parse(j['date'] as String),
    weatherCode: (j['weather_code'] as num).toInt(),
    tempMax: (j['temp_max'] as num).toDouble(),
    tempMin: (j['temp_min'] as num).toDouble(),
    sunrise: DateTime.parse(j['sunrise'] as String),
    sunset: DateTime.parse(j['sunset'] as String),
    precipitationSum: (j['precip_sum'] as num).toDouble(),
    windSpeedMax: (j['wind_max'] as num).toDouble(),
    iconCode: j['icon_code'] as String? ?? 'cloudy',
    description: j['description'] as String? ?? '',
  );
}

// ─── Weather ──────────────────────────────────────────────────────────────────

class Weather {
  final double temp;
  final double tempMin;
  final double tempMax;
  final String description;
  final String iconCode;
  final double feelsLike;
  final double windSpeed;
  final int humidity;
  final int pressure;
  final int cloudiness;
  final double precipitation;
  final int weatherCode;
  final bool isDay;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime fetchedAt;
  final int rawTimezoneOffsetSeconds;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  const Weather({
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.iconCode,
    required this.feelsLike,
    required this.windSpeed,
    required this.humidity,
    required this.pressure,
    required this.cloudiness,
    required this.precipitation,
    required this.weatherCode,
    required this.isDay,
    required this.sunrise,
    required this.sunset,
    required this.fetchedAt,
    required this.rawTimezoneOffsetSeconds,
    this.hourly = const [],
    this.daily = const [],
  });

  IconData get icon => weatherIcon(iconCode);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Weather) return false;
    return temp == other.temp &&
        description == other.description &&
        iconCode == other.iconCode &&
        feelsLike == other.feelsLike &&
        windSpeed == other.windSpeed &&
        humidity == other.humidity &&
        cloudiness == other.cloudiness &&
        fetchedAt == other.fetchedAt;
  }

  @override
  int get hashCode => Object.hash(
    temp, description, iconCode, feelsLike,
    windSpeed, humidity, cloudiness, fetchedAt,
  );

  Map<String, dynamic> toJson() => {
    'temp': temp,
    'temp_min': tempMin,
    'temp_max': tempMax,
    'description': description,
    'iconCode': iconCode,
    'feelsLike': feelsLike,
    'windSpeed': windSpeed,
    'humidity': humidity,
    'pressure': pressure,
    'cloudiness': cloudiness,
    'precipitation': precipitation,
    'weather_code': weatherCode,
    'is_day': isDay,
    'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000,
    'sunset': sunset.millisecondsSinceEpoch ~/ 1000,
    'fetchedAt': fetchedAt.millisecondsSinceEpoch,
    'rawTimezoneOffsetSeconds': rawTimezoneOffsetSeconds,
    'hourly': hourly.map((h) => h.toJson()).toList(),
    'daily': daily.map((d) => d.toJson()).toList(),
  };

  static Weather fromJson(Map<String, dynamic> json) {
    final sunriseValue = json['sunrise'] as int;
    final sunsetValue = json['sunset'] as int;
    final sunriseMs = sunriseValue > 10000000000 ? sunriseValue : sunriseValue * 1000;
    final sunsetMs = sunsetValue > 10000000000 ? sunsetValue : sunsetValue * 1000;
    final rawFetchedAt = _toInt(json['fetchedAt'] ?? json['dt']);
    final fetchedAtMs = rawFetchedAt > 10000000000 ? rawFetchedAt : rawFetchedAt * 1000;

    final hourlyList = (json['hourly'] as List? ?? [])
        .map((e) => HourlyForecast.fromJson(e as Map<String, dynamic>))
        .toList();
    final dailyList = (json['daily'] as List? ?? [])
        .map((e) => DailyForecast.fromJson(e as Map<String, dynamic>))
        .toList();

    return Weather(
      temp: _toDouble(json['temp']),
      tempMin: _toDouble(json['temp_min']),
      tempMax: _toDouble(json['temp_max']),
      description: json['description'] as String,
      iconCode: json['iconCode'] as String,
      feelsLike: _toDouble(json['feelsLike']),
      windSpeed: _toDouble(json['windSpeed']),
      humidity: _toInt(json['humidity']),
      pressure: _toInt(json['pressure']),
      cloudiness: _toInt(json['cloudiness']),
      precipitation: _toDouble(json['precipitation']),
      weatherCode: _toInt(json['weather_code']),
      isDay: json['is_day'] as bool? ?? true,
      sunrise: DateTime.fromMillisecondsSinceEpoch(sunriseMs, isUtc: true),
      sunset: DateTime.fromMillisecondsSinceEpoch(sunsetMs, isUtc: true),
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(fetchedAtMs),
      rawTimezoneOffsetSeconds: _toInt(json['rawTimezoneOffsetSeconds']),
      hourly: hourlyList,
      daily: dailyList,
    );
  }

  static double _toDouble(dynamic value) => (value as num?)?.toDouble() ?? 0.0;
  static int _toInt(dynamic value) => (value as num?)?.toInt() ?? 0;
}