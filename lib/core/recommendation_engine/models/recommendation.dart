import 'package:flutter/material.dart';

enum RecommendationCategory { activity, clothing, wellness, food, social, indoor, outdoor }

enum RecommendationPriority { low, medium, high, urgent }

class Recommendation {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final RecommendationCategory category;
  final RecommendationPriority priority;
  final double relevanceScore;
  final String debugReason; // Для отладки: почему сработала рекомендация

  const Recommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.category,
    required this.priority,
    required this.relevanceScore,
    this.debugReason = '',
  });

  // Для сортировки: приоритет важнее релевантности
  int get sortValue => priority.index * 1000 + (relevanceScore * 100).toInt();
}