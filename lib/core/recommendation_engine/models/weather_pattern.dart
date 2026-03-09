// lib/core/recommendation_engine/models/weather_pattern.dart
import 'package:weatherfy/core/recommendation_engine/models/fallback_recommendation.dart';

import 'recommendation_context.dart';

class WeatherPattern {
  final String id;
  final Map<String, String> name;
  final Map<String, dynamic> conditions;
  final List<String> boostCategories;
  final List<String> avoidCategories;
  final double boostMultiplier;
  final List<FallbackRecommendation> fallbackRecommendations;

  WeatherPattern({
    required this.id,
    required this.name,
    required this.conditions,
    required this.boostCategories,
    required this.avoidCategories,
    required this.boostMultiplier,
    required this.fallbackRecommendations,
  });

  bool matches(RecommendationContext context) {
    // Проверка температуры
    if (conditions['temperature_range'] != null) {
      final range = conditions['temperature_range'] as List;
      if (context.temperature < range[0] || context.temperature > range[1]) {
        return false;
      }
    }

    if (conditions['temperature_min'] != null) {
      if (context.temperature < conditions['temperature_min']) return false;
    }

    if (conditions['temperature_max'] != null) {
      if (context.temperature > conditions['temperature_max']) return false;
    }

    // Проверка осадков
    if (conditions['precipitation_include'] != null) {
      final include = List<String>.from(conditions['precipitation_include']);
      if (!include.contains(context.precipitationType)) return false;
    }

    if (conditions['precipitation_max'] != null) {
      if (context.precipitationAmount > conditions['precipitation_max']) {
        return false;
      }
    }

    // Проверка ветра
    if (conditions['wind_min'] != null) {
      if (context.windSpeed < conditions['wind_min']) return false;
    }

    if (conditions['wind_max'] != null) {
      if (context.windSpeed > conditions['wind_max']) return false;
    }

    // Проверка облачности
    if (conditions['cloudiness_max'] != null) {
      if (context.cloudiness > conditions['cloudiness_max']) return false;
    }

    return true;
  }

  factory WeatherPattern.fromJson(Map<String, dynamic> json) {
    return WeatherPattern(
      id: json['id'] as String,
      name: Map<String, String>.from(json['name'] as Map),
      conditions: json['conditions'] as Map<String, dynamic>,
      boostCategories: List<String>.from(json['boost_categories'] ?? []),
      avoidCategories: List<String>.from(json['avoid_categories'] ?? []),
      boostMultiplier: (json['boost_multiplier'] as num?)?.toDouble() ?? 1.0,
      fallbackRecommendations: (json['fallback_recommendations'] as List?)
          ?.map((e) => FallbackRecommendation.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}