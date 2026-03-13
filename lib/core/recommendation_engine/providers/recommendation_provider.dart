import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:weatherfy/core/constants/api_constants.dart';
import 'package:weatherfy/core/mood_engine/mood_model.dart';
import 'package:weatherfy/core/recommendation_engine/engine/recommendation_engine.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_context.dart';
import 'package:weatherfy/core/utils/climate_zone_resolver.dart';
import 'package:weatherfy/domain/entities/city.dart';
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

/// Провайдер для контекста рекомендаций
final recommendationContextProvider = FutureProvider.family<RecommendationContext?, City>(
      (ref, city) async {
    try {
      final weatherAsync = ref.watch(
        weatherNotifierProvider((cityId: city.id, lat: city.lat, lon: city.lon)),
      );

      if (weatherAsync.isLoading || !weatherAsync.hasValue) return null;

      final weather = weatherAsync.value;
      if (weather == null) {
        debugPrint('⚠️ No weather data for ${city.name}');
        return null;
      }

      // Запрашиваем mood у бэкенда вместо локального MoodEngine
      final climateZone = getClimateZone(city.lat);
      final mood = await _fetchMoodFromBackend(weather, city.lat, climateZone);

      final now = DateTime.now();
      final context = RecommendationContext(
        mood: mood,
        weather: weather,
        currentTime: now,
        climateZone: climateZone,
        latitude: city.lat,
        isDaytime: _isDaytime(now, weather.sunrise, weather.sunset),
        season: _getSeason(now, city.lat),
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
      final context = await ref.watch(recommendationContextProvider(city).future);
      if (context == null) {
        debugPrint('⚠️ No context available for ${city.name}');
        return [];
      }

      final engine = await ref.watch(recommendationEngineProvider.future);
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

/// Провайдер для отладочной информации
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

/// Принудительное обновление рекомендаций
final recommendationRefreshProvider = Provider.family<void, City>((ref, city) {
  ref.invalidate(cityRecommendationsProvider(city));
  ref.invalidate(recommendationContextProvider(city));
});

// ─── Helpers ──────────────────────────────────────────────────────────────────

Future<MoodModel> _fetchMoodFromBackend(
    dynamic weather,
    double latitude,
    String climateZone,
    ) async {
  final uri = Uri.parse('${ApiConstants.backendBaseUrl}/mood');
  final response = await http.post(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'weather': {
        'temp': weather.temp,
        'feels_like': weather.feelsLike,
        'humidity': weather.humidity,
        'cloudiness': weather.cloudiness,
        'wind_speed': weather.windSpeed,
        'description': weather.description,
        'icon': weather.iconCode,
        'sunrise': weather.sunrise.toIso8601String(),
        'sunset': weather.sunset.toIso8601String(),
      },
      'latitude': latitude,
      'climate_zone': climateZone,
    }),
  );

  if (response.statusCode != 200) {
    throw Exception('Backend mood error: ${response.statusCode}');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;
  return MoodModel(
    energy: (json['energy'] as num).toDouble(),
    valence: (json['valence'] as num).toDouble(),
  );
}

bool _isDaytime(DateTime now, DateTime sunrise, DateTime sunset) {
  final adjustedSunset =
  sunset.isBefore(sunrise) ? sunset.add(const Duration(days: 1)) : sunset;
  return now.isAfter(sunrise) && now.isBefore(adjustedSunset);
}

String _getSeason(DateTime date, double latitude) {
  final m = date.month;
  final north = latitude >= 0;
  if (north) {
    if (m == 12 || m <= 2) return 'winter';
    if (m <= 5) return 'spring';
    if (m <= 8) return 'summer';
    return 'autumn';
  } else {
    if (m == 12 || m <= 2) return 'summer';
    if (m <= 5) return 'autumn';
    if (m <= 8) return 'winter';
    return 'spring';
  }
}