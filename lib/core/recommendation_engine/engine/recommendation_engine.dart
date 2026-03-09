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

  // Кэш для последнего результата
  RecommendationContext? _lastContext;
  List<Recommendation>? _lastResult;

  RecommendationEngine(
      this._configs,
      this._energyProfiles,
      this._weatherPatterns,
      this._locale,
      );

  static Future<RecommendationEngine> initialize({String locale = 'ru'}) async {
    final configs = await RecommendationLoader.loadRecommendations();
    final energyProfiles = await RecommendationLoader.loadEnergyProfiles();
    final weatherPatterns = await RecommendationLoader.loadWeatherPatterns();

    return RecommendationEngine(configs, energyProfiles, weatherPatterns, locale);
  }

  List<Recommendation> generate(RecommendationContext context) {
    // Проверяем кэш
    if (_lastContext != null && _contextsEqual(_lastContext!, context)) {
      return _lastResult!;
    }

    // 1. Находим текущий профиль энергии и погодный паттерн
    final energyProfile = _findEnergyProfile(context.energy);
    final weatherPattern = _findWeatherPattern(context);

    // 2. Фильтрация конфигов по условиям
    final matched = _configs.where((config) => config.matches(context)).toList();

    List<Recommendation> recommendations;

    if (matched.isEmpty) {
      // Генерируем fallback на основе профилей
      recommendations = _generateSmartFallbacks(context, energyProfile, weatherPattern);
    } else {
      // 3. Преобразуем в рекомендации с учётом бустов
      recommendations = matched.map((config) {
        var rec = config.toRecommendation(context, _locale);

        // Применяем бусты от погодного паттерна
        if (weatherPattern != null) {
          rec = _applyWeatherBoost(rec, weatherPattern);
        }

        return rec;
      }).toList();

      // 4. Сортируем по приоритету и релевантности
      recommendations.sort((a, b) => b.sortValue.compareTo(a.sortValue));

      // 5. Обеспечиваем разнообразие категорий
      recommendations = _diversifyRecommendations(recommendations, maxCount: 5);

      // 6. Если слишком мало рекомендаций, добавляем fallback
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

    // Сохраняем в кэш
    _lastContext = context;
    _lastResult = recommendations;

    return recommendations;
  }

  /// Находит подходящий профиль энергии
  EnergyProfile? _findEnergyProfile(double energy) {
    return _energyProfiles.firstWhere(
          (profile) => profile.matches(energy),
      orElse: () => _energyProfiles.first, // fallback на первый
    );
  }

  /// Находит подходящий погодный паттерн
  WeatherPattern? _findWeatherPattern(RecommendationContext context) {
    // Возвращаем первый подходящий паттерн с наивысшим приоритетом
    for (final pattern in _weatherPatterns) {
      if (pattern.matches(context)) {
        return pattern;
      }
    }
    return null;
  }

  /// Применяет буст от погодного паттерна
  Recommendation _applyWeatherBoost(
      Recommendation rec,
      WeatherPattern pattern,
      ) {
    // Проверяем, нужно ли бустить эту категорию
    final shouldBoost = pattern.boostCategories.contains(rec.category.name);
    final shouldAvoid = pattern.avoidCategories.contains(rec.category.name);

    if (shouldAvoid) {
      // Снижаем релевантность для избегаемых категорий
      return Recommendation(
        id: rec.id,
        title: rec.title,
        description: rec.description,
        icon: rec.icon,
        color: rec.color,
        category: rec.category,
        priority: rec.priority,
        relevanceScore: rec.relevanceScore * 0.5, // Штраф
        debugReason: rec.debugReason,
      );
    }

    if (shouldBoost) {
      // Повышаем релевантность для бустимых категорий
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

  /// Генерирует умные fallback-рекомендации на основе профилей
  List<Recommendation> _generateSmartFallbacks(
      RecommendationContext context,
      EnergyProfile? energyProfile,
      WeatherPattern? weatherPattern, {
        int? limit,
      }) {
    final fallbacks = <Recommendation>[];
    final usedCategories = <String>{};

    // 1. Добавляем fallback'и из профиля энергии
    if (energyProfile != null) {
      for (final fbRec in energyProfile.fallbackRecommendations) {
        if (limit != null && fallbacks.length >= limit) break;
        if (usedCategories.contains(fbRec.category)) continue;

        fallbacks.add(_createRecommendationFromFallback(fbRec, context));
        usedCategories.add(fbRec.category);
      }
    }

    // 2. Добавляем fallback'и из погодного паттерна
    if (weatherPattern != null) {
      for (final fbRec in weatherPattern.fallbackRecommendations) {
        if (limit != null && fallbacks.length >= limit) break;
        if (usedCategories.contains(fbRec.category)) continue;

        fallbacks.add(_createRecommendationFromFallback(fbRec, context));
        usedCategories.add(fbRec.category);
      }
    }

    // 3. Если всё ещё мало, добавляем универсальные
    if (fallbacks.isEmpty || (limit != null && fallbacks.length < limit)) {
      fallbacks.addAll(_generateUniversalFallbacks(context, usedCategories, limit));
    }

    return fallbacks.take(limit ?? 5).toList();
  }

  /// Создаёт Recommendation из FallbackRecommendation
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

  /// Генерирует универсальные fallback-рекомендации
  List<Recommendation> _generateUniversalFallbacks(
      RecommendationContext context,
      Set<String> usedCategories,
      int? limit,
      ) {
    final universalFallbacks = <Recommendation>[];

    // На основе температуры
    if (!usedCategories.contains('wellness')) {
      if (context.temperature < 0) {
        universalFallbacks.add(_createFallback(
          'Согрейтесь',
          'Заварите горячий чай и укутайтесь в плед',
          Icons.local_cafe,
          Colors.orange,
          RecommendationCategory.wellness,
        ));
        usedCategories.add('wellness');
      } else if (context.temperature > 28) {
        universalFallbacks.add(_createFallback(
          'Освежитесь',
          'Пейте больше воды и избегайте прямых солнечных лучей',
          Icons.ac_unit,
          Colors.blue,
          RecommendationCategory.wellness,
        ));
        usedCategories.add('wellness');
      }
    }

    // На основе осадков
    if (!usedCategories.contains('indoor') &&
        (context.precipitationType == 'rain' || context.precipitationType == 'heavy_rain')) {
      universalFallbacks.add(_createFallback(
        'Уютный день дома',
        'Идеальное время для домашних дел или отдыха',
        Icons.home,
        Colors.brown,
        RecommendationCategory.indoor,
      ));
      usedCategories.add('indoor');
    }

    // На основе энергии (если ещё не добавлено)
    if (!usedCategories.contains('activity')) {
      if (context.energy < 0.3) {
        universalFallbacks.add(_createFallback(
          'Отдохните',
          'Позвольте себе немного расслабиться',
          Icons.spa,
          Colors.purple,
          RecommendationCategory.wellness,
        ));
      } else if (context.energy > 0.7) {
        universalFallbacks.add(_createFallback(
          'Будьте активны',
          'Используйте свою энергию для продуктивных дел',
          Icons.fitness_center,
          Colors.green,
          RecommendationCategory.activity,
        ));
      }
    }

    // Универсальная рекомендация (последний резерв)
    if (universalFallbacks.isEmpty) {
      universalFallbacks.add(_createFallback(
        'Прислушайтесь к себе',
        'Сегодня идеальный день для заботы о себе',
        Icons.self_improvement,
        Colors.teal,
        RecommendationCategory.wellness,
      ));
    }

    return universalFallbacks.take(limit ?? 3).toList();
  }

  /// Вспомогательный метод для создания fallback-рекомендации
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

  /// Обеспечивает разнообразие категорий
  List<Recommendation> _diversifyRecommendations(
      List<Recommendation> recommendations, {
        required int maxCount,
      }) {
    final result = <Recommendation>[];
    final usedCategories = <RecommendationCategory>{};

    // Первый проход: по одной из каждой категории
    for (final rec in recommendations) {
      if (!usedCategories.contains(rec.category)) {
        result.add(rec);
        usedCategories.add(rec.category);
        if (result.length >= maxCount) return result;
      }
    }

    // Второй проход: добираем оставшиеся места
    for (final rec in recommendations) {
      if (!result.contains(rec)) {
        result.add(rec);
        if (result.length >= maxCount) return result;
      }
    }

    return result;
  }

  /// Проверяет равенство контекстов для кэширования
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

  /// Для отладки: показать все совпадения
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

  /// Очистка кэша (для hot reload)
  void clearCache() {
    _lastContext = null;
    _lastResult = null;
  }
}