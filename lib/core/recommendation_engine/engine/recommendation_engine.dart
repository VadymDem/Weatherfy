import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_config.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_context.dart';
import 'package:weatherfy/core/recommendation_engine/models/energy_profile.dart';
import 'package:weatherfy/core/recommendation_engine/models/weather_pattern.dart';
import 'package:weatherfy/core/recommendation_engine/models/fallback_recommendation.dart';
import 'package:weatherfy/core/recommendation_engine/loaders/recommendation_loader.dart';

class RecommendationEngine {
  final List<RecommendationConfig> _configs;
  final List<EnergyProfile> _energyProfiles;
  final List<WeatherPattern> _weatherPatterns;
  final String _locale;

  RecommendationContext? _lastContext;
  List<Recommendation>? _lastResult;

  RecommendationEngine(
      this._configs,
      this._energyProfiles,
      this._weatherPatterns,
      this._locale,
      );

  static Future<RecommendationEngine> initialize({String locale = 'uk'}) async {
    final configs = await RecommendationLoader.loadRecommendations();
    final energyProfiles = await RecommendationLoader.loadEnergyProfiles();
    final weatherPatterns = await RecommendationLoader.loadWeatherPatterns();

    return RecommendationEngine(configs, energyProfiles, weatherPatterns, locale);
  }

  List<Recommendation> generate(RecommendationContext context) {
    if (_lastContext != null && _contextsEqual(_lastContext!, context)) {
      return _lastResult!;
    }

    final energyProfile = _findEnergyProfile(context.energy);
    final weatherPattern = _findWeatherPattern(context);

    final matched = _configs.where((config) => config.matches(context)).toList();

    List<Recommendation> recommendations;

    if (matched.isEmpty) {
      recommendations = _generateSmartFallbacks(context, energyProfile, weatherPattern);
    } else {
      recommendations = matched.map((config) {
        var rec = config.toRecommendation(context, _locale);

        if (weatherPattern != null) {
          rec = _applyWeatherBoost(rec, weatherPattern);
        }

        return rec;
      }).toList();

      recommendations.sort((a, b) => b.sortValue.compareTo(a.sortValue));

      recommendations = _diversifyRecommendations(recommendations, maxCount: 5);

      if (recommendations.length < 3) {
        final fallbacks = _generateSmartFallbacks(
          context,
          energyProfile,
          weatherPattern,
          limit: 3 - recommendations.length,
        );
        recommendations.addAll(fallbacks);
      }
    }

    _lastContext = context;
    _lastResult = recommendations;

    return recommendations;
  }

  EnergyProfile? _findEnergyProfile(double energy) {
    return _energyProfiles.firstWhere(
          (profile) => profile.matches(energy),
      orElse: () => _energyProfiles.first,
    );
  }

  WeatherPattern? _findWeatherPattern(RecommendationContext context) {
    for (final pattern in _weatherPatterns) {
      if (pattern.matches(context)) {
        return pattern;
      }
    }
    return null;
  }

  Recommendation _applyWeatherBoost(
      Recommendation rec,
      WeatherPattern pattern,
      ) {
    final shouldBoost = pattern.boostCategories.contains(rec.category.name);
    final shouldAvoid = pattern.avoidCategories.contains(rec.category.name);

    if (shouldAvoid) {
      return Recommendation(
        id: rec.id,
        title: rec.title,
        description: rec.description,
        icon: rec.icon,
        color: rec.color,
        category: rec.category,
        priority: rec.priority,
        relevanceScore: rec.relevanceScore * 0.5,
        debugReason: rec.debugReason,
      );
    }

    if (shouldBoost) {
      return Recommendation(
        id: rec.id,
        title: rec.title,
        description: rec.description,
        icon: rec.icon,
        color: rec.color,
        category: rec.category,
        priority: rec.priority,
        relevanceScore: rec.relevanceScore * pattern.boostMultiplier,
        debugReason: '${rec.debugReason} + weather_boost',
      );
    }

    return rec;
  }

  List<Recommendation> _generateSmartFallbacks(
      RecommendationContext context,
      EnergyProfile? energyProfile,
      WeatherPattern? weatherPattern, {
        int? limit,
      }) {
    final fallbacks = <Recommendation>[];
    final usedCategories = <String>{};

    if (energyProfile != null) {
      for (final fbRec in energyProfile.fallbackRecommendations) {
        if (limit != null && fallbacks.length >= limit) break;
        if (usedCategories.contains(fbRec.category)) continue;

        fallbacks.add(_createRecommendationFromFallback(fbRec, context));
        usedCategories.add(fbRec.category);
      }
    }

    if (weatherPattern != null) {
      for (final fbRec in weatherPattern.fallbackRecommendations) {
        if (limit != null && fallbacks.length >= limit) break;
        if (usedCategories.contains(fbRec.category)) continue;

        fallbacks.add(_createRecommendationFromFallback(fbRec, context));
        usedCategories.add(fbRec.category);
      }
    }

    if (fallbacks.isEmpty || (limit != null && fallbacks.length < limit)) {
      fallbacks.addAll(_generateUniversalFallbacks(context, usedCategories, limit));
    }

    return fallbacks.take(limit ?? 5).toList();
  }

  Recommendation _createRecommendationFromFallback(
      FallbackRecommendation fbRec,
      RecommendationContext context,
      ) {
    return Recommendation(
      id: 'fallback_${fbRec.category}_${DateTime.now().millisecondsSinceEpoch}',
      title: fbRec.title[_locale] ?? fbRec.title['en'] ?? fbRec.title.values.first,
      description: fbRec.description[_locale] ?? fbRec.description['en'] ?? fbRec.description.values.first,
      icon: RecommendationConfig.parseIcon(fbRec.icon),
      color: RecommendationConfig.parseColor(fbRec.color),
      category: RecommendationConfig.parseCategory(fbRec.category),
      priority: RecommendationPriority.medium,
      relevanceScore: 0.6,
      debugReason: 'fallback from profile',
    );
  }

  List<Recommendation> _generateUniversalFallbacks(
      RecommendationContext context,
      Set<String> usedCategories,
      int? limit,
      ) {
    final universalFallbacks = <Recommendation>[];

    if (!usedCategories.contains('wellness')) {
      if (context.temperature < 0) {
        universalFallbacks.add(_createFallback(
          'Зігрійтеся',
          'Заваріть гарячий чай і закутайтеся в плед',
          Icons.local_cafe,
          Colors.orange,
          RecommendationCategory.wellness,
        ));
        usedCategories.add('wellness');
      } else if (context.temperature > 28) {
        universalFallbacks.add(_createFallback(
          'Освіжіться',
          'Пийте більше води та уникайте прямих сонячних променів',
          Icons.ac_unit,
          Colors.blue,
          RecommendationCategory.wellness,
        ));
        usedCategories.add('wellness');
      }
    }

    if (!usedCategories.contains('indoor') &&
        (context.precipitationType == 'rain' || context.precipitationType == 'heavy_rain')) {
      universalFallbacks.add(_createFallback(
        'Затишний день вдома',
        'Ідеальний час для домашніх справ або відпочинку',
        Icons.home,
        Colors.brown,
        RecommendationCategory.indoor,
      ));
      usedCategories.add('indoor');
    }

    if (!usedCategories.contains('activity')) {
      if (context.energy < 0.3) {
        universalFallbacks.add(_createFallback(
          'Відпочиньте',
          'Дозвольте собі трохи розслабитися',
          Icons.spa,
          Colors.purple,
          RecommendationCategory.wellness,
        ));
      } else if (context.energy > 0.7) {
        universalFallbacks.add(_createFallback(
          'Будьте активні',
          'Використовуйте свою енергію для продуктивних справ',
          Icons.fitness_center,
          Colors.green,
          RecommendationCategory.activity,
        ));
      }
    }

    if (universalFallbacks.isEmpty) {
      universalFallbacks.add(_createFallback(
        'Прислухайтеся до себе',
        'Сьогодні ідеальний день для турботи про себе',
        Icons.self_improvement,
        Colors.teal,
        RecommendationCategory.wellness,
      ));
    }

    return universalFallbacks.take(limit ?? 3).toList();
  }

  Recommendation _createFallback(
      String title,
      String description,
      IconData icon,
      Color color,
      RecommendationCategory category,
      ) {
    return Recommendation(
      id: 'fallback_universal_${title.hashCode}_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      icon: icon,
      color: color,
      category: category,
      priority: RecommendationPriority.medium,
      relevanceScore: 0.5,
      debugReason: 'universal fallback',
    );
  }

  List<Recommendation> _diversifyRecommendations(
      List<Recommendation> recommendations, {
        required int maxCount,
      }) {
    final result = <Recommendation>[];
    final usedCategories = <RecommendationCategory>{};

    for (final rec in recommendations) {
      if (!usedCategories.contains(rec.category)) {
        result.add(rec);
        usedCategories.add(rec.category);
        if (result.length >= maxCount) return result;
      }
    }

    for (final rec in recommendations) {
      if (!result.contains(rec)) {
        result.add(rec);
        if (result.length >= maxCount) return result;
      }
    }

    return result;
  }

  bool _contextsEqual(RecommendationContext a, RecommendationContext b) {
    return a.energy == b.energy &&
        a.valence == b.valence &&
        a.temperature == b.temperature &&
        a.precipitationType == b.precipitationType &&
        a.precipitationAmount == b.precipitationAmount &&
        a.windSpeed == b.windSpeed &&
        a.cloudiness == b.cloudiness &&
        a.isDaytime == b.isDaytime &&
        a.season == b.season;
  }

  List<Map<String, dynamic>> debugAllMatches(RecommendationContext context) {
    final energyProfile = _findEnergyProfile(context.energy);
    final weatherPattern = _findWeatherPattern(context);

    return [
      {
        'type': 'context',
        'energy_profile': energyProfile?.id ?? 'none',
        'weather_pattern': weatherPattern?.id ?? 'none',
        'context': context.toString(),
      },
      ..._configs.map((config) {
        final matches = config.matches(context);
        return {
          'type': 'config',
          'id': config.id,
          'category': config.categoryKey,
          'matches': matches,
          'reason': matches ? config.conditions.debugReason(context) : 'no match',
        };
      }),
    ];
  }

  void clearCache() {
    _lastContext = null;
    _lastResult = null;
  }
}