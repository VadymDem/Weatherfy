// lib/presentation/recommendation_screen/widgets/recommendation_list.dart
import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/recommendation_tile.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/no_recommendations.dart';

class RecommendationList extends StatelessWidget {
  final List<Recommendation> recommendations;

  const RecommendationList({
    required this.recommendations,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const NoRecommendations();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.lightbulb,
              size: 18,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 6),
            Text(
              'Советы для вас сегодня',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...recommendations.map(
              (rec) => RecommendationTile(recommendation: rec),
        ),
      ],
    );
  }
}