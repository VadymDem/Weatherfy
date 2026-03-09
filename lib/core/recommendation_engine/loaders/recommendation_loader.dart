import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_config.dart';
import 'package:weatherfy/core/recommendation_engine/models/energy_profile.dart';
import 'package:weatherfy/core/recommendation_engine/models/weather_pattern.dart';

class RecommendationLoader {
  static final _configCache = <String, List<RecommendationConfig>>{};
  static List<EnergyProfile>? _energyProfiles;
  static List<WeatherPattern>? _weatherPatterns;

  static const _configPath = 'assets/recommendations/index.json';
  static const _energyPath = 'assets/recommendations/conditions/energy_profiles.json';
  static const _weatherPath = 'assets/recommendations/conditions/weather_patterns.json';

  static Future<List<RecommendationConfig>> loadRecommendations() async {
    if (_configCache.containsKey('all')) return _configCache['all']!;

    try {
      final indexData = await rootBundle.loadString(_configPath);
      final index = json.decode(indexData) as Map<String, dynamic>;
      final files = List<String>.from(index['recommendation_files'] ?? []);
      final allRecommendations = <RecommendationConfig>[];

      for (final file in files) {
        final path = 'assets/recommendations/$file';
        final data = await rootBundle.loadString(path);
        final jsonMap = json.decode(data) as Map<String, dynamic>;

        final recs = (jsonMap['recommendations'] as List?)
            ?.map((json) => RecommendationConfig.fromJson(json as Map<String, dynamic>))
            .whereType<RecommendationConfig>()
            .toList() ?? [];

        allRecommendations.addAll(recs);
        debugPrint('✅ Loaded ${recs.length} recommendations from $file');
      }

      _configCache['all'] = allRecommendations;
      debugPrint('📦 Total recommendations: ${allRecommendations.length}');

      return allRecommendations;
    } catch (e, stack) {
      debugPrint('❌ Failed to load recommendations: $e\n$stack');
      return [];
    }
  }

  static Future<List<EnergyProfile>> loadEnergyProfiles() async {
    if (_energyProfiles != null) return _energyProfiles!;

    try {
      final data = await rootBundle.loadString(_energyPath);
      final json = jsonDecode(data) as Map<String, dynamic>;

      _energyProfiles = (json['energy_profiles'] as List)
          .map((e) => EnergyProfile.fromJson(e as Map<String, dynamic>))
          .toList();

      debugPrint('✅ Loaded ${_energyProfiles!.length} energy profiles');
      return _energyProfiles!;
    } catch (e) {
      debugPrint('❌ Failed to load energy profiles: $e');
      return [];
    }
  }

  static Future<List<WeatherPattern>> loadWeatherPatterns() async {
    if (_weatherPatterns != null) return _weatherPatterns!;

    try {
      final data = await rootBundle.loadString(_weatherPath);
      final json = jsonDecode(data) as Map<String, dynamic>;

      _weatherPatterns = (json['weather_patterns'] as List)
          .map((e) => WeatherPattern.fromJson(e as Map<String, dynamic>))
          .toList();

      debugPrint('✅ Loaded ${_weatherPatterns!.length} weather patterns');
      return _weatherPatterns!;
    } catch (e) {
      debugPrint('❌ Failed to load weather patterns: $e');
      return [];
    }
  }

  static void clearCache() {
    _configCache.clear();
    _energyProfiles = null;
    _weatherPatterns = null;
  }
}