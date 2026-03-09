// lib/core/recommendation_engine/models/recommendation_config.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation_context.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/core/recommendation_engine/engine/condition_evaluator.dart';

class RecommendationConfig {
  final String id;
  final String categoryKey;
  final String priorityKey;
  final ConditionSet conditions;
  final Map<String, RecommendationContent> content; // locale → content
  final RecommendationUI ui;

  RecommendationConfig({
    required this.id,
    required this.categoryKey,
    required this.priorityKey,
    required this.conditions,
    required this.content,
    required this.ui,
  });

  // Делаем методы публичными для использования в Engine
  static IconData parseIcon(String? iconName) => _parseIcon(iconName);
  static Color parseColor(String? colorHex) => _parseColor(colorHex);
  static RecommendationCategory parseCategory(String key) => _parseCategory(key);
  static RecommendationPriority parsePriority(String key) => _parsePriority(key);

  bool matches(RecommendationContext context) => conditions.evaluate(context);

  Recommendation toRecommendation(RecommendationContext context, String locale) {
    final contentLocale = content[locale] ?? content['en'] ?? content.values.first;
    final relevance = ConditionEvaluator.calculateRelevance(this, context);

    return Recommendation(
      id: '${id}_${DateTime.now().millisecondsSinceEpoch}',
      title: contentLocale.title,
      description: contentLocale.description,
      icon: _parseIcon(ui.icon),
      color: _parseColor(ui.color),
      category: _parseCategory(categoryKey),
      priority: _parsePriority(priorityKey),
      relevanceScore: relevance,
      debugReason: kDebugMode ? conditions.debugReason(context) : '',
    );
  }

  static IconData _parseIcon(String? iconName) {
    if (iconName == null) return Icons.lightbulb;

    final map = {
      'directions_run': Icons.directions_run,
      'museum': Icons.museum,
      'sports_gymnastics': Icons.sports_gymnastics,
      'sports_yoga': Icons.self_improvement,
      'restaurant': Icons.restaurant,
      'beach_access': Icons.beach_access,
      'home': Icons.home,
      'umbrella': Icons.umbrella,
      'ac_unit': Icons.ac_unit,
      'wb_sunny': Icons.wb_sunny,
      'nightlight_round': Icons.nights_stay,
      'local_cafe': Icons.local_cafe,
      'fitness_center': Icons.fitness_center,
      'spa': Icons.spa,
      'movie': Icons.movie,
      'book': Icons.book,
      'shopping_cart': Icons.shopping_cart,
      'directions_walk': Icons.directions_walk,
      'pool': Icons.pool,
      'kitesurfing': Icons.kitesurfing,
      'lightbulb': Icons.lightbulb,
      'self_improvement': Icons.self_improvement,
      'sports_baseball': Icons.sports_baseball,
      'sports_basketball': Icons.sports_basketball,
      'sports_cricket': Icons.sports_cricket,
      'sports_football': Icons.sports_football,
      'sports_tennis': Icons.sports_tennis,
      'sports_volleyball': Icons.sports_volleyball,
      'sports_soccer': Icons.sports_soccer,
      'local_florist': Icons.local_florist,
      'local_gas_station': Icons.local_gas_station,
      'local_hospital': Icons.local_hospital,
      'local_pizza': Icons.local_pizza,
      'local_library': Icons.local_library,
      'local_atm': Icons.local_atm,
      'local_play': Icons.local_play,
      'local_movies': Icons.local_movies,
      'local_car_wash': Icons.local_car_wash,
      'local_shipping': Icons.local_shipping,
      'local_offer': Icons.local_offer,
      'local_mall': Icons.local_mall,
      'local_printshop': Icons.local_printshop,
      'local_pharmacy': Icons.local_pharmacy,
      'local_laundry_service': Icons.local_laundry_service,
      'local_fire_department': Icons.local_fire_department,
      'local_police': Icons.local_police,
      'local_taxi': Icons.local_taxi,
      'local_phone': Icons.local_phone,
      'local_post_office': Icons.local_post_office,
      'local_printshop': Icons.local_printshop,
      'local_gas_station': Icons.local_gas_station,
      'local_car_wash': Icons.local_car_wash,
      'local_shipping': Icons.local_shipping,
      'local_offer': Icons.local_offer,
      'local_mall': Icons.local_mall,
      'local_printshop': Icons.local_printshop,
      'local_pharmacy': Icons.local_pharmacy,
      'local_laundry_service': Icons.local_laundry_service,
      'local_fire_department': Icons.local_fire_department,
      'local_police': Icons.local_police,
      'local_taxi': Icons.local_taxi,
      'local_phone': Icons.local_phone,
      'local_post_office': Icons.local_post_office,
    };

    return map[iconName] ?? Icons.lightbulb;
  }

  static Color _parseColor(String? colorHex) {
    if (colorHex == null || !colorHex.startsWith('#')) return Colors.blue;
    return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
  }

  static RecommendationCategory _parseCategory(String key) {
    final map = {
      'activity': RecommendationCategory.activity,
      'clothing': RecommendationCategory.clothing,
      'wellness': RecommendationCategory.wellness,
      'food': RecommendationCategory.food,
      'social': RecommendationCategory.social,
      'indoor': RecommendationCategory.indoor,
      'outdoor': RecommendationCategory.outdoor,
    };
    return map[key] ?? RecommendationCategory.activity;
  }

  static RecommendationPriority _parsePriority(String key) {
    final map = {
      'low': RecommendationPriority.low,
      'medium': RecommendationPriority.medium,
      'high': RecommendationPriority.high,
      'urgent': RecommendationPriority.urgent,
    };
    return map[key] ?? RecommendationPriority.medium;
  }

  factory RecommendationConfig.fromJson(Map<String, dynamic> json) {
    return RecommendationConfig(
      id: json['id'] as String, // ✅ Исправлено: не id_
      categoryKey: json['category'] as String,
      priorityKey: json['priority'] as String,
      conditions: ConditionSet.fromJson(json['conditions'] as Map<String, dynamic>),
      content: (json['content'] as Map<String, dynamic>).map((locale, contentJson) =>
          MapEntry(locale, RecommendationContent.fromJson(contentJson as Map<String, dynamic>))),
      ui: RecommendationUI.fromJson(json['ui'] as Map<String, dynamic>),
    );
  }
}

class RecommendationContent {
  final String title;
  final String description;

  RecommendationContent({required this.title, required this.description});

  factory RecommendationContent.fromJson(Map<String, dynamic> json) {
    return RecommendationContent(
      title: json['title'] as String,
      description: json['description'] as String,
    );
  }
}

class RecommendationUI {
  final String? icon;
  final String? color;

  RecommendationUI({this.icon, this.color});

  factory RecommendationUI.fromJson(Map<String, dynamic> json) {
    return RecommendationUI(
      icon: json['icon'] as String?,
      color: json['color'] as String?,
    );
  }
}