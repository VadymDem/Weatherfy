class FallbackRecommendation {
  final String category;
  final Map<String, String> title;
  final Map<String, String> description;
  final String icon;
  final String color;

  FallbackRecommendation({
    required this.category,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  factory FallbackRecommendation.fromJson(Map<String, dynamic> json) {
    return FallbackRecommendation(
      category: json['category'] as String,
      title: Map<String, String>.from(json['title'] as Map),
      description: Map<String, String>.from(json['description'] as Map),
      icon: json['icon'] as String,
      color: json['color'] as String,
    );
  }
}