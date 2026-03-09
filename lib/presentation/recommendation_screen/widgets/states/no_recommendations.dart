// lib/presentation/recommendation_screen/widgets/states/no_recommendations.dart
import 'package:flutter/material.dart';

class NoRecommendations extends StatelessWidget {
  const NoRecommendations({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lightbulb_outline, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'Нет персонализированных советов',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Попробуйте добавить другой город или подождите обновления погоды',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}