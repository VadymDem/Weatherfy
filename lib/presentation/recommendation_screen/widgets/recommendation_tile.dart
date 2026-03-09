// lib/presentation/recommendation_screen/widgets/recommendation_tile.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/category_badge.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/recommendation_details_sheet.dart';

class RecommendationTile extends StatelessWidget {
  final Recommendation recommendation;

  const RecommendationTile({
    required this.recommendation,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: recommendation.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: recommendation.color,
            width: 4,
          ),
        ),
      ),
      child: InkWell(
        onTap: () => _showDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Иконка
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: recommendation.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  recommendation.icon,
                  size: 24,
                  color: recommendation.color,
                ),
              ),
              const SizedBox(width: 12),

              // Контент
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recommendation.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recommendation.description,
                      style: TextStyle(
                        color: Colors.grey[700],
                        height: 1.4,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CategoryBadge(
                      category: recommendation.category,
                      priority: recommendation.priority,
                    ),
                  ],
                ),
              ),

              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => RecommendationDetailsSheet(
        recommendation: recommendation,
      ),
    );
  }
}

class _DebugReason extends StatelessWidget {
  final String reason;

  const _DebugReason({required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.code, size: 10, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              reason,
              style: TextStyle(
                fontSize: 9,
                color: Colors.grey[700],
                fontFamily: 'monospace',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}