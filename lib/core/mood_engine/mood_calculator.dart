import 'dart:math' as math;
import 'package:weatherfy/core/mood_engine/mood_config_loader.dart';
import 'package:weatherfy/core/mood_engine/mood_model.dart';

class MoodCalculator {
  static Future<MoodModel> calculateMood({
    required double temperature,
    required int cloudinessPercent,
    required String precipitationType,
    required double windSpeed,
    required DateTime currentTime,
    required DateTime sunrise,
    required DateTime sunset,
    required String climateZone,
    required double latitude,
  }) async {
    final baseConfig = await MoodConfigLoader.loadBaseConfig();
    final zoneConfig = await MoodConfigLoader.loadZoneConfig(climateZone);

    // Safe access with null checks
    double energy = _toDouble(baseConfig['initial']?['energy'] ?? 0.5);
    double valence = _toDouble(baseConfig['initial']?['valence'] ?? 0.5);

    final sensitivity = zoneConfig['zone_sensitivity'] ?? {};

    // 1️⃣ Температура с интерполяцией
    final tempCategory = _getTemperatureCategory(temperature, zoneConfig);
    final tempRanges = zoneConfig['temperature_ranges'] as Map<String, dynamic>?;
    if (tempRanges != null && tempRanges.containsKey(tempCategory)) {
      final tempRange = tempRanges[tempCategory] as List<dynamic>?;
      if (tempRange != null && tempRange.length >= 2) {
        final mid = (_toDouble(tempRange[0]) + _toDouble(tempRange[1])) / 2;
        final span = (_toDouble(tempRange[1]) - _toDouble(tempRange[0])) / 2;
        final tempFactor = span > 0 ? ((temperature - mid).abs()) / span : 0.0;

        final tempWeights = (baseConfig['factors']?['temperature'] as Map<String, dynamic>?)?[tempCategory] as Map<String, dynamic>?;
        if (tempWeights != null) {
          final factor = _toDouble(sensitivity['temperature']?[tempCategory] ?? 1.0);
          energy += _toDouble(tempWeights['energy'] ?? 0.0) * tempFactor * factor;
          valence += _toDouble(tempWeights['valence'] ?? 0.0) * tempFactor * factor;
        }
      }
    }

    // 2️⃣ Облачность с плавным влиянием
    final cloudFactor = cloudinessPercent / 100.0; // 0–1
    final cloudWeights = baseConfig['factors']?['cloudiness'] as Map<String, dynamic>?;
    if (cloudWeights != null) {
      energy += cloudFactor * _toDouble(cloudWeights['overcast']?['energy'] ?? 0.0);
      valence += cloudFactor * _toDouble(cloudWeights['overcast']?['valence'] ?? 0.0);
    }

    // 3️⃣ Осадки с учётом ветра (дискомфорт)
    final precipWeights = (baseConfig['factors']?['precipitation'] as Map<String, dynamic>?)?[precipitationType] as Map<String, dynamic>?;
    final precipFactor = _toDouble(sensitivity['precipitation']?[precipitationType] ?? 1.0);
    if (precipWeights != null) {
      final combinedFactor = 1 + (windSpeed / 10); // сильный ветер усиливает дискомфорт
      energy += _toDouble(precipWeights['energy'] ?? 0.0) * precipFactor * combinedFactor;
      valence += _toDouble(precipWeights['valence'] ?? 0.0) * precipFactor * combinedFactor;
    }

    // 4️⃣ Ветер с плавной шкалой
    final windWeights = baseConfig['factors']?['wind'] as Map<String, dynamic>?;
    if (windWeights != null) {
      final windEnergy = windSpeed < 3
          ? _toDouble(windWeights['calm']?['energy'] ?? 0.0)
          : windSpeed < 7
          ? _toDouble(windWeights['breezy']?['energy'] ?? 0.0) * (windSpeed / 7)
          : windSpeed < 12
          ? _toDouble(windWeights['windy']?['energy'] ?? 0.0) * (windSpeed / 12)
          : _toDouble(windWeights['storm']?['energy'] ?? 0.0);
      final windValence = windSpeed < 3
          ? _toDouble(windWeights['calm']?['valence'] ?? 0.0)
          : windSpeed < 7
          ? _toDouble(windWeights['breezy']?['valence'] ?? 0.0) * (windSpeed / 7)
          : windSpeed < 12
          ? _toDouble(windWeights['windy']?['valence'] ?? 0.0) * (windSpeed / 12)
          : _toDouble(windWeights['storm']?['valence'] ?? 0.0);
      energy += windEnergy;
      valence += windValence;
    }

    // 5️⃣ Время суток плавно
    final dayProgress = _getDayProgress(currentTime, sunrise, sunset);
    energy += 0.2 * math.sin(dayProgress * math.pi); // максимум энергии к полудню
    valence += 0.15 * math.sin(dayProgress * math.pi);

    // 6️⃣ Сезонное отклонение с нелинейным эффектом
    final season = _getSeason(currentTime, latitude);
    final seasonalNorm = zoneConfig['norms']?['temperature']?[season] as Map<String, dynamic>?;
    if (seasonalNorm != null) {
      final normTemp = _toDouble(seasonalNorm['expected'] ?? temperature);
      final tolerance = _toDouble(seasonalNorm['tolerance'] ?? 10.0);
      if (tolerance > 0) {
        final delta = (temperature - normTemp) / tolerance;
        final clampedDelta = math.min(math.max(delta, -1.0), 1.0);
        final deltaFactor = math.pow(clampedDelta.abs(), 1.5).toDouble();
        energy += deltaFactor * 0.1;
        valence += clampedDelta > 0 ? deltaFactor * 0.05 : -deltaFactor * 0.15;
      }
    }

    // 7️⃣ Нормализация
    energy = math.min(math.max(energy, 0.0), 1.0);
    valence = math.min(math.max(valence, 0.0), 1.0);

    return MoodModel(energy: energy, valence: valence);
  }

  static double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return 0.0;
  }

  static String _getTemperatureCategory(double temp, Map<String, dynamic> zoneConfig) {
    final ranges = zoneConfig['temperature_ranges'] as Map<String, dynamic>?;
    if (ranges == null || ranges.isEmpty) {
      // Fallback категории
      if (temp < -10) return 'freezing';
      if (temp < 5) return 'cold';
      if (temp < 15) return 'cool';
      if (temp < 25) return 'mild';
      if (temp < 35) return 'warm';
      return 'very_hot';
    }

    for (final category in ranges.keys) {
      final range = ranges[category];
      if (range is List && range.length >= 2) {
        final min = _toDouble(range[0]);
        final max = _toDouble(range[1]);
        if (temp >= min && temp < max) return category;
      }
    }

    // Определяем граничные случаи
    final firstEntry = ranges.entries.firstOrNull;
    if (firstEntry != null) {
      final firstRange = firstEntry.value;
      if (firstRange is List && firstRange.isNotEmpty) {
        if (temp < _toDouble(firstRange[0])) return 'freezing';
      }
    }
    return 'very_hot';
  }

  static double _getDayProgress(DateTime now, DateTime sunrise, DateTime sunset) {
    final adjustedSunset = sunset.isBefore(sunrise) ? sunset.add(const Duration(days: 1)) : sunset;
    if (now.isBefore(sunrise)) return 0.0;
    if (now.isAfter(adjustedSunset)) return 1.0;
    final totalDay = adjustedSunset.difference(sunrise).inSeconds.toDouble();
    if (totalDay <= 0) return 0.5; // Защита от деления на ноль
    final elapsed = now.difference(sunrise).inSeconds.toDouble();
    return elapsed / totalDay;
  }

  static String _getSeason(DateTime date, double latitude) {
    final month = date.month;
    final isNorthernHemisphere = latitude >= 0;
    if (isNorthernHemisphere) {
      if (month == 12 || month <= 2) return 'winter';
      if (month <= 5) return 'spring';
      if (month <= 8) return 'summer';
      return 'autumn';
    } else {
      if (month == 12 || month <= 2) return 'summer';
      if (month <= 5) return 'autumn';
      if (month <= 8) return 'winter';
      return 'spring';
    }
  }
}