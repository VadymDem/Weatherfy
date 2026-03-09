// lib/core/recommendation_engine/providers/recommendation_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/recommendation_engine/engine/recommendation_engine.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_context.dart';
import 'package:weatherfy/core/mood_engine/mood_engine.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/core/utils/climate_zone_resolver.dart';
import 'package:weatherfy/presentation/weather_screen/providers/weather_provider.dart';

/// Провайдер для инициализированного движка рекомендаций (синглтон)
final recommendationEngineProvider = FutureProvider<RecommendationEngine>((ref) async {
  debugPrint('🚀 Initializing RecommendationEngine...');

  try {
    final engine = await RecommendationEngine.initialize(locale: 'ru');
    debugPrint('✅ RecommendationEngine initialized successfully');
    return engine;
  } catch (e, stack) {
    debugPrint('❌ Failed to initialize RecommendationEngine: $e');
    debugPrint(stack.toString());
    rethrow;
  }
});

/// Провайдер для контекста рекомендаций (отдельно от генерации)
final recommendationContextProvider = FutureProvider.family<RecommendationContext?, City>(
      (ref, city) async {
    try {
      // ✅ Заменяем weatherAutoProvider на weatherNotifierProvider
      final weatherAsync = ref.watch(
        weatherNotifierProvider((cityId: city.id, lat: city.lat, lon: city.lon)),
      );

      // Если погода ещё загружается или есть ошибка без данных, возвращаем null
      if (weatherAsync.isLoading || !weatherAsync.hasValue) {
        return null;
      }

      final weather = weatherAsync.value;
      if (weather == null) {
        debugPrint('⚠️ No weather data for ${city.name}');
        return null;
      }

      // Рассчитываем настроение
      final climateZone = getClimateZone(city.lat);
      final mood = await MoodEngine.calculateMoodFromWeather(
        weather: weather,
        latitude: city.lat,
        climateZone: climateZone,
      );

      // Создаём контекст
      final now = DateTime.now();
      final isDaytime = _isDaytime(now, weather.sunrise, weather.sunset);
      final season = _getSeason(now, city.lat);

      final context = RecommendationContext(
        mood: mood,
        weather: weather,
        currentTime: now,
        climateZone: climateZone,
        latitude: city.lat,
        isDaytime: isDaytime,
        season: season,
      );

      debugPrint('📍 Context created for ${city.name}: $context');
      return context;
    } catch (e, stack) {
      debugPrint('❌ Error creating context for ${city.name}: $e');
      debugPrint(stack.toString());
      return null;
    }
  },
);

/// Провайдер для получения рекомендаций по городу
final cityRecommendationsProvider = FutureProvider.family<List<Recommendation>, City>(
      (ref, city) async {
    try {
      // Получаем контекст (он автоматически перезапустится при изменении погоды)
      final context = await ref.watch(recommendationContextProvider(city).future);

      if (context == null) {
        debugPrint('⚠️ No context available for ${city.name}, returning empty recommendations');
        return [];
      }

      // Получаем движок
      final engine = await ref.watch(recommendationEngineProvider.future);

      // Генерируем рекомендации
      final recommendations = engine.generate(context);

      debugPrint('✅ Generated ${recommendations.length} recommendations for ${city.name}');

      if (kDebugMode) {
        for (final rec in recommendations) {
          debugPrint('  📌 ${rec.title} (${rec.category.name}) - ${rec.relevanceScore.toStringAsFixed(2)}');
        }
      }

      return recommendations;
    } catch (e, stack) {
      debugPrint('❌ Error generating recommendations for ${city.name}: $e');
      debugPrint(stack.toString());
      return [];
    }
  },
);

/// Провайдер для отладочной информации (только в debug-режиме)
final recommendationDebugProvider = FutureProvider.family<List<Map<String, dynamic>>, City>(
      (ref, city) async {
    if (!kDebugMode) return [];

    try {
      final context = await ref.watch(recommendationContextProvider(city).future);
      if (context == null) return [];

      final engine = await ref.watch(recommendationEngineProvider.future);
      return engine.debugAllMatches(context);
    } catch (e) {
      debugPrint('❌ Error in debug provider: $e');
      return [];
    }
  },
);

/// Провайдер для принудительного обновления рекомендаций
final recommendationRefreshProvider = Provider.family<void, City>((ref, city) {
  // Инвалидируем кэш рекомендаций для города
  ref.invalidate(cityRecommendationsProvider(city));
  ref.invalidate(recommendationContextProvider(city));
});

// ============================================================================
// Вспомогательные функции
// ============================================================================

/// Определяет, является ли текущее время дневным
bool _isDaytime(DateTime now, DateTime sunrise, DateTime sunset) {
  // Обрабатываем случай, когда закат переходит на следующий день
  final adjustedSunset = sunset.isBefore(sunrise)
      ? sunset.add(const Duration(days: 1))
      : sunset;

  return now.isAfter(sunrise) && now.isBefore(adjustedSunset);
}

/// Определяет сезон на основе даты и широты
String _getSeason(DateTime date, double latitude) {
  final month = date.month;
  final isNorthernHemisphere = latitude >= 0;

  if (isNorthernHemisphere) {
    // Северное полушарие
    if (month == 12 || month <= 2) return 'winter';
    if (month >= 3 && month <= 5) return 'spring';
    if (month >= 6 && month <= 8) return 'summer';
    return 'autumn'; // 9-11
  } else {
    // Южное полушарие (сезоны противоположны)
    if (month == 12 || month <= 2) return 'summer';
    if (month >= 3 && month <= 5) return 'autumn';
    if (month >= 6 && month <= 8) return 'winter';
    return 'spring'; // 9-11
  }
}