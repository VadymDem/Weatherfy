import 'package:weatherfy/core/mood_engine/mood_model.dart';
import 'package:weatherfy/domain/entities/weather.dart';

class RecommendationContext {
  final MoodModel mood;
  final Weather weather;
  final DateTime currentTime;
  final String climateZone;
  final double latitude;
  final bool isDaytime;
  final String season;

  // Кэшированные вычисления
  final String _precipitationType;
  final double _precipitationAmount;

  RecommendationContext({
    required this.mood,
    required this.weather,
    required this.currentTime,
    required this.climateZone,
    required this.latitude,
    required this.isDaytime,
    required this.season,
  })  : _precipitationAmount = weather.precipitation ?? 0.0,
        _precipitationType = _determinePrecipitationType(weather);

  // Геттеры для внешнего доступа
  double get energy => mood.energy;
  double get valence => mood.valence;
  double get temperature => weather.temp;
  String get precipitationType => _precipitationType;
  double get precipitationAmount => _precipitationAmount;
  int get cloudiness => weather.cloudiness;
  double get windSpeed => weather.windSpeed;
  DateTime get sunrise => weather.sunrise;
  DateTime get sunset => weather.sunset;
  String get description => weather.description;

  /// Определяет тип осадков на основе количества и описания
  static String _determinePrecipitationType(Weather weather) {
    final amount = weather.precipitation ?? 0.0;
    final desc = weather.description.toLowerCase();

    // Если нет осадков
    if (amount == 0.0) {
      if (desc.contains('clear') ||
          desc.contains('ясно') ||
          desc.contains('sunny') ||
          desc.contains('солнечно')) {
        return 'none';
      }
      if (desc.contains('cloud') || desc.contains('облач')) {
        return 'cloudy';
      }
      return 'none';
    }

    // Определяем тип по описанию
    if (desc.contains('snow') || desc.contains('снег')) {
      return amount <= 2.5 ? 'light_snow' : amount <= 10 ? 'snow' : 'heavy_snow';
    }

    if (desc.contains('rain') || desc.contains('дожд') || desc.contains('ливень')) {
      if (amount <= 1.0) return 'drizzle';
      if (amount <= 2.5) return 'light_rain';
      if (amount <= 10.0) return 'rain';
      return 'heavy_rain';
    }

    if (desc.contains('shower') || desc.contains('ливн')) {
      return 'heavy_rain';
    }

    if (desc.contains('thunderstorm') || desc.contains('гроз')) {
      return 'thunderstorm';
    }

    if (desc.contains('hail') || desc.contains('град')) {
      return 'hail';
    }

    // Фолбэк по количеству
    if (amount <= 1.0) return 'drizzle';
    if (amount <= 2.5) return 'light_rain';
    if (amount <= 10.0) return 'rain';
    return 'heavy_rain';
  }

  @override
  String toString() => 'Context(energy:$energy, valence:$valence, temp:$temperature°C, '
      'precip:$precipitationType (${precipitationAmount}mm), wind:$windSpeed m/s, '
      'clouds:$cloudiness%, daytime:$isDaytime, season:$season)';
}