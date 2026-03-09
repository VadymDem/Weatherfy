import 'package:flutter/material.dart';
import 'package:weatherfy/presentation/effects/snow/snowflake.dart';

class SnowPainter extends CustomPainter {
  final List<Snowflake> flakes;

  static final Paint _paint = Paint()
    ..color = Colors.white.withOpacity(0.35)
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  SnowPainter(this.flakes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final f in flakes) {
      f.update(size);
      canvas.drawCircle(
        Offset(f.x, f.y),
        f.radius,
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => true;
}
