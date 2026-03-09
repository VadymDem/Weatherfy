import 'package:weatherfy/core/recommendation_engine/models/fallback_recommendation.dart';

class EnergyProfile {
  final String id;
  final double minEnergy;
  final double maxEnergy;
  final Map<String, String> labels;
  final List<String> preferredActivities;
  final List<String> avoidActivities;
  final List<FallbackRecommendation> fallbackRecommendations;

  EnergyProfile({
    required this.id,
    required this.minEnergy,
    required this.maxEnergy,
    required this.labels,
    required this.preferredActivities,
    required this.avoidActivities,
    required this.fallbackRecommendations,
  });

  bool matches(double energy) => energy >= minEnergy && energy <= maxEnergy;

  factory EnergyProfile.fromJson(Map<String, dynamic> json) {
    final range = json['range'] as List;
    return EnergyProfile(
      id: json['id'] as String,
      minEnergy: (range[0] as num).toDouble(),
      maxEnergy: (range[1] as num).toDouble(),
      labels: Map<String, String>.from(json['labels'] as Map),
      preferredActivities: List<String>.from(json['preferred_activities'] ?? []),
      avoidActivities: List<String>.from(json['avoid_activities'] ?? []),
      fallbackRecommendations: (json['fallback_recommendations'] as List?)
          ?.map((e) => FallbackRecommendation.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}