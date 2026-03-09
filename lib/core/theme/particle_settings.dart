class ParticleSettings {
  final double speed;
  final int count;
  final double size;
  final bool enabled; // ← новое поле

  const ParticleSettings({
    this.speed = 1.0,
    this.count = 60,
    this.size = 8.0,
    this.enabled = true, // по умолчанию включено
  });

  factory ParticleSettings.fromJson(Map<String, dynamic> json) {
    return ParticleSettings(
      speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
      count: json['count'] as int? ?? 60,
      size: (json['size'] as num?)?.toDouble() ?? 8.0,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'speed': speed,
      'count': count,
      'size': size,
      'enabled': enabled,
    };
  }
}