import 'dart:math';
import 'dart:ui';

class Snowflake {
  double x;
  double y;
  final double radius;
  final double speed;
  final double amplitude;
  final double frequency;
  double phase;

  Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.amplitude,
    required this.frequency,
    required this.phase,
  });

  void update(Size size) {
    y += speed;
    x += sin(phase) * amplitude;
    phase += frequency;

    if (y > size.height + radius) {
      y = -radius;
      x = (phase * 1000) % size.width;
    }

    if (x < -radius) x = size.width + radius;
    if (x > size.width + radius) x = -radius;
  }
}
