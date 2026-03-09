// lib/presentation/recommendation_screen/widgets/recommendation_details_sheet.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/category_badge.dart';

class RecommendationDetailsSheet extends StatelessWidget {
  final Recommendation recommendation;

  const RecommendationDetailsSheet({
    required this.recommendation,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: recommendation.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  recommendation.icon,
                  size: 32,
                  color: recommendation.color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recommendation.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    CategoryBadge(
                      category: recommendation.category,
                      priority: recommendation.priority,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Описание
          Text(
            recommendation.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // Релевантность
          Row(
            children: [
              Icon(Icons.stars, color: recommendation.color),
              const SizedBox(width: 8),
              Text(
                'Релевантность: ${(recommendation.relevanceScore * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: recommendation.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}