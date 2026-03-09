// lib/presentation/recommendation_screen/utils/recommendation_utils.dart
import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';

class RecommendationUtils {
  RecommendationUtils._();

  static String getCategoryLabel(RecommendationCategory category) {
    switch (category) {
      case RecommendationCategory.activity:
        return 'Активность';
      case RecommendationCategory.clothing:
        return 'Одежда';
      case RecommendationCategory.wellness:
        return 'Здоровье';
      case RecommendationCategory.food:
        return 'Питание';
      case RecommendationCategory.social:
        return 'Общение';
      case RecommendationCategory.indoor:
        return 'В помещении';
      case RecommendationCategory.outdoor:
        return 'На улице';
    }
  }

  static Color getCategoryColor(RecommendationCategory category) {
    switch (category) {
      case RecommendationCategory.activity:
        return Colors.blue;
      case RecommendationCategory.clothing:
        return Colors.purple;
      case RecommendationCategory.wellness:
        return Colors.green;
      case RecommendationCategory.food:
        return Colors.orange;
      case RecommendationCategory.social:
        return Colors.pink;
      case RecommendationCategory.indoor:
        return Colors.brown;
      case RecommendationCategory.outdoor:
        return Colors.teal;
    }
  }
}