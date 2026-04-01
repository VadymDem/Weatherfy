import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/category_badge.dart';

class RecommendationTile extends StatelessWidget {
  final Recommendation recommendation;

  const RecommendationTile({
    required this.recommendation,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: recommendation.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: recommendation.color, width: 3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Иконка
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: recommendation.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                recommendation.icon,
                size: 20,
                color: recommendation.color,
              ),
            ),
            const SizedBox(width: 10),

            // Контент
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recommendation.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    recommendation.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withOpacity(0.7),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  CategoryBadge(
                    category: recommendation.category,
                    priority: recommendation.priority,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}