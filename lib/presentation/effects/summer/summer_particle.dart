import 'dart:math';
import 'dart:ui';

enum ParticleType {
  sun,        // солнечные блики
  pollen,     // пыльца
  sparkle,    // искорки света
}

class SummerParticle {
  double x;
  double y;
  final double size;
  final double speed;
  final double driftX;
  final double driftY;
  final double rotationSpeed;
  double phase;
  double rotation;
  final Color color;
  final ParticleType type;

  // Для пульсации
  double pulsePhase;
  final double pulseSpeed;
  final double pulseAmplitude;

  // Для мерцания
  double opacity;
  double opacityPhase;
  final double opacitySpeed;

  // Для траектории бабочек
  double flutterPhase;
  final double flutterAmplitude;

  SummerParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.driftX,
    required this.driftY,
    required this.rotationSpeed,
    required this.phase,
    required this.color,
    required this.type,
    this.rotation = 0,
    this.pulsePhase = 0,
    this.pulseSpeed = 0.05,
    this.pulseAmplitude = 0.3,
    this.opacity = 1.0,
    this.opacityPhase = 0,
    this.opacitySpeed = 0.02,
    this.flutterPhase = 0,
    this.flutterAmplitude = 2.0,
  });

  void update(Size canvasSize) {
    // Обновление фаз
    phase += rotationSpeed;
    rotation += rotationSpeed * 0.5;
    pulsePhase += pulseSpeed;
    opacityPhase += opacitySpeed;
    flutterPhase += 0.1;

    // Пульсация размера
    final pulseFactor = 1.0 + sin(pulsePhase) * pulseAmplitude;

    // Мерцание прозрачности
    opacity = 0.3 + (sin(opacityPhase) * 0.4 + 0.4);

    // Движение в зависимости от типа
    switch (type) {
      case ParticleType.sun:
      // Солнечные блики медленно плавают
        x += cos(phase * 0.5) * driftX * speed * 0.3;
        y += sin(phase * 0.3) * driftY * speed * 0.3;
        break;

      case ParticleType.pollen:
      // Пыльца дрейфует с ветром
        x += driftX * speed;
        y += sin(phase) * 0.5 + driftY * speed * 0.2;
        break;

      case ParticleType.sparkle:
      // Искорки хаотично мерцают
        x += cos(phase * 2) * driftX * speed * 0.5;
        y += sin(phase * 1.5) * driftY * speed * 0.5;
        break;
    }

    // Границы с учетом типа
    final buffer = size * 2;
    if (x < -buffer) x = canvasSize.width + buffer;
    if (x > canvasSize.width + buffer) x = -buffer;
    if (y < -buffer) y = canvasSize.height + buffer;
    if (y > canvasSize.height + buffer) y = -buffer;
  }

  double getCurrentSize() {
    return size * (1.0 + sin(pulsePhase) * pulseAmplitude);
  }
}