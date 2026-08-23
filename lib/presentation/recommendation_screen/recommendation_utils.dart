import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';

class RecommendationUtils {
  RecommendationUtils._();

  static String getCategoryLabel(RecommendationCategory category) {
    switch (category) {
      case RecommendationCategory.activity:
        return 'Активність';
      case RecommendationCategory.clothing:
        return 'Одяг';
      case RecommendationCategory.wellness:
        return 'Здоров\'я';
      case RecommendationCategory.food:
        return 'Харчування';
      case RecommendationCategory.social:
        return 'Спілкування';
      case RecommendationCategory.indoor:
        return 'У приміщенні';
      case RecommendationCategory.outdoor:
        return 'На вулиці';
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