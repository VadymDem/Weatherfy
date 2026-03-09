import 'package:weatherfy/core/mood_engine/mood_calculator.dart';
import 'package:weatherfy/core/mood_engine/mood_model.dart';
import 'package:weatherfy/domain/entities/weather.dart';

class MoodEngine {
  /// Вычисляет настроение по погодным данным, городу и климатической зоне
  static Future<MoodModel> calculateMoodFromWeather({
    required Weather weather,
    required double latitude, // ← добавлено
    required String climateZone,
  }) async {
    return MoodCalculator.calculateMood(
      temperature: weather.temp,
      cloudinessPercent: weather.cloudiness,
      precipitationType: _getPrecipitationType(weather),
      windSpeed: weather.windSpeed,
      currentTime: DateTime.now().toUtc(),
      sunrise: weather.sunrise,
      sunset: weather.sunset,
      climateZone: climateZone,
      latitude: latitude, // ← передаём
    );
  }

  static String _getPrecipitationType(Weather weather) {
    final desc = weather.description.toLowerCase();
    if (desc.contains('rain')) return 'light_rain';
    if (desc.contains('snow')) return 'light_snow';
    return 'none';
  }
}