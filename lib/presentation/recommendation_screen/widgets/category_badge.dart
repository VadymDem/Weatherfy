import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/presentation/recommendation_screen/recommendation_utils.dart';

class CategoryBadge extends StatelessWidget {
  final RecommendationCategory category;
  final RecommendationPriority priority;

  const CategoryBadge({
    required this.category,
    required this.priority,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: RecommendationUtils.getCategoryColor(category).withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        RecommendationUtils.getCategoryLabel(category),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: RecommendationUtils.getCategoryColor(category),
        ),
      ),
    );
  }
}