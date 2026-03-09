import 'dart:math';
import 'dart:ui';

class Leaf {
  double x;
  double y;
  final double size;
  final double fallSpeed;
  final double windStrength;
  final double rotationSpeed;
  double angle;
  double phase;
  final Color color;

  Leaf({
    required this.x,
    required this.y,
    required this.size,
    required this.fallSpeed,
    required this.windStrength,
    required this.rotationSpeed,
    required this.angle,
    required this.phase,
    required this.color,
  });

  void update(Size canvasSize) {
    y += fallSpeed;
    x += sin(phase) * windStrength;
    angle += rotationSpeed;
    phase += 0.02;

    if (y > canvasSize.height + size) {
      y = -size;
      x = Random().nextDouble() * canvasSize.width;
    }

    if (x < -size) x = canvasSize.width + size;
    if (x > canvasSize.width + size) x = -size;
  }
}
