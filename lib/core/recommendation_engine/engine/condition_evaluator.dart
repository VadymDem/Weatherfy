import 'package:weatherfy/core/recommendation_engine/models/recommendation_config.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_context.dart';

class ConditionSet {
  final double? energyMin;
  final double? energyMax;
  final double? valenceMin;
  final double? valenceMax;
  final List<String>? precipitationInclude;
  final List<String>? precipitationExclude;
  final double? precipitationMin; // Минимальное количество осадков (мм)
  final double? precipitationMax; // Максимальное количество осадков (мм)
  final double? temperatureMin;
  final double? temperatureMax;
  final double? windMax;
  final double? cloudinessMax;
  final bool? daytimeOnly;
  final bool? nighttimeOnly;
  final List<String>? seasonInclude;
  final List<String>? seasonExclude;

  ConditionSet({
    this.energyMin,
    this.energyMax,
    this.valenceMin,
    this.valenceMax,
    this.precipitationInclude,
    this.precipitationExclude,
    this.precipitationMin,
    this.precipitationMax,
    this.temperatureMin,
    this.temperatureMax,
    this.windMax,
    this.cloudinessMax,
    this.daytimeOnly,
    this.nighttimeOnly,
    this.seasonInclude,
    this.seasonExclude,
  });

  bool evaluate(RecommendationContext context) {
    // Проверка настроения
    if (energyMin != null && context.energy < energyMin!) return false;
    if (energyMax != null && context.energy > energyMax!) return false;
    if (valenceMin != null && context.valence < valenceMin!) return false;
    if (valenceMax != null && context.valence > valenceMax!) return false;

    // Проверка типа осадков
    if (precipitationInclude != null &&
        !precipitationInclude!.contains(context.precipitationType)) return false;
    if (precipitationExclude != null &&
        precipitationExclude!.contains(context.precipitationType)) return false;

    // Проверка количества осадков
    if (precipitationMin != null && context.precipitationAmount < precipitationMin!) return false;
    if (precipitationMax != null && context.precipitationAmount > precipitationMax!) return false;

    // Проверка температуры
    if (temperatureMin != null && context.temperature < temperatureMin!) return false;
    if (temperatureMax != null && context.temperature > temperatureMax!) return false;

    // Проверка ветра и облачности
    if (windMax != null && context.windSpeed > windMax!) return false;
    if (cloudinessMax != null && context.cloudiness > cloudinessMax!) return false;

    // Проверка времени суток
    if (daytimeOnly == true && !context.isDaytime) return false;
    if (nighttimeOnly == true && context.isDaytime) return false;

    // Проверка сезона
    if (seasonInclude != null && !seasonInclude!.contains(context.season)) return false;
    if (seasonExclude != null && seasonExclude!.contains(context.season)) return false;

    return true;
  }

  String debugReason(RecommendationContext context) {
    final reasons = <String>[];

    if (energyMin != null && context.energy >= energyMin!) reasons.add('energy≥${energyMin!.toStringAsFixed(1)}');
    if (energyMax != null && context.energy <= energyMax!) reasons.add('energy≤${energyMax!.toStringAsFixed(1)}');
    if (valenceMin != null && context.valence >= valenceMin!) reasons.add('valence≥${valenceMin!.toStringAsFixed(1)}');

    if (precipitationInclude != null && precipitationInclude!.contains(context.precipitationType)) {
      reasons.add('precip=$context.precipitationType');
    }
    if (precipitationMin != null && context.precipitationAmount >= precipitationMin!) {
      reasons.add('precip≥${precipitationMin!.toStringAsFixed(1)}mm');
    }

    if (temperatureMin != null && context.temperature >= temperatureMin!) {
      reasons.add('temp≥${temperatureMin!.toStringAsFixed(1)}°C');
    }
    if (temperatureMax != null && context.temperature <= temperatureMax!) {
      reasons.add('temp≤${temperatureMax!.toStringAsFixed(1)}°C');
    }

    if (windMax != null && context.windSpeed <= windMax!) {
      reasons.add('wind≤${windMax!.toStringAsFixed(1)}m/s');
    }

    if (daytimeOnly == true && context.isDaytime) reasons.add('daytime');
    if (nighttimeOnly == true && !context.isDaytime) reasons.add('nighttime');

    if (seasonInclude != null && seasonInclude!.contains(context.season)) {
      reasons.add('season=$context.season');
    }

    return reasons.isNotEmpty ? reasons.join(', ') : 'matched';
  }

  factory ConditionSet.fromJson(Map<String, dynamic> json) {
    return ConditionSet(
      energyMin: _toDouble(json['energy_min']),
      energyMax: _toDouble(json['energy_max']),
      valenceMin: _toDouble(json['valence_min']),
      valenceMax: _toDouble(json['valence_max']),
      precipitationInclude: _toStringList(json['precipitation_include']),
      precipitationExclude: _toStringList(json['precipitation_exclude']),
      precipitationMin: _toDouble(json['precipitation_min']),
      precipitationMax: _toDouble(json['precipitation_max']),
      temperatureMin: _toDouble(json['temperature_min']),
      temperatureMax: _toDouble(json['temperature_max']),
      windMax: _toDouble(json['wind_max']),
      cloudinessMax: _toDouble(json['cloudiness_max']),
      daytimeOnly: json['daytime_only'] as bool?,
      nighttimeOnly: json['nighttime_only'] as bool?,
      seasonInclude: _toStringList(json['season_include']),
      seasonExclude: _toStringList(json['season_exclude']),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return null;
  }

  static List<String>? _toStringList(dynamic value) {
    if (value == null) return null;
    if (value is List) return List<String>.from(value.map((e) => e.toString()));
    return null;
  }
}

class ConditionEvaluator {
  static double calculateRelevance(RecommendationConfig config, RecommendationContext context) {
    double score = 1.0;

    // Бонусы за "идеальное" совпадение
    if (config.conditions.energyMin != null) {
      final diff = context.energy - config.conditions.energyMin!;
      if (diff > 0.2) score += 0.1;
    }

    if (config.conditions.temperatureMin != null &&
        context.temperature > config.conditions.temperatureMin! + 5) {
      score += 0.05;
    }

    if (config.conditions.precipitationInclude?.contains(context.precipitationType) == true) {
      score += 0.15;
    }

    // Бонус за точное попадание в диапазон количества осадков
    if (config.conditions.precipitationMin != null &&
        config.conditions.precipitationMax != null) {
      final min = config.conditions.precipitationMin!;
      final max = config.conditions.precipitationMax!;
      final amount = context.precipitationAmount;

      if (amount >= min && amount <= max) {
        // Чем ближе к центру диапазона, тем выше бонус
        final rangeCenter = (min + max) / 2;
        final distance = (amount - rangeCenter).abs();
        final rangeWidth = max - min;
        final bonus = 0.1 * (1 - (distance / (rangeWidth / 2)).clamp(0.0, 1.0));
        score += bonus;
      }
    }

    // Штрафы за пограничные условия
    if (config.conditions.energyMax != null &&
        context.energy > config.conditions.energyMax! - 0.1) {
      score -= 0.2;
    }

    if (config.conditions.temperatureMax != null &&
        context.temperature > config.conditions.temperatureMax! - 2) {
      score -= 0.15;
    }

    return score.clamp(0.0, 1.5);
  }
}