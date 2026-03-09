import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'summer_particle.dart';

class SummerParticlePainter extends CustomPainter {
  final List<SummerParticle> particles;

  static final Paint _fillPaint = Paint()
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  static final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true
    ..strokeWidth = 1.0;

  SummerParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      p.update(size);

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);

      switch (p.type) {
        case ParticleType.sun:
          _drawSunGlow(canvas, p);
          break;
        case ParticleType.pollen:
          _drawPollen(canvas, p);
          break;
        case ParticleType.sparkle:
          _drawSparkle(canvas, p);
          break;
      }

      canvas.restore();
    }
  }

  void _drawSunGlow(Canvas canvas, SummerParticle p) {
    final currentSize = p.getCurrentSize();

    // Внешнее свечение (градиент)
    final gradient = RadialGradient(
      colors: [
        p.color.withOpacity(p.opacity * 0.6),
        p.color.withOpacity(p.opacity * 0.3),
        p.color.withOpacity(0),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    _fillPaint.shader = gradient.createShader(
      Rect.fromCircle(center: Offset.zero, radius: currentSize),
    );

    canvas.drawCircle(Offset.zero, currentSize, _fillPaint);
    _fillPaint.shader = null;

    // Яркое ядро
    _fillPaint.color = p.color.withOpacity(p.opacity * 0.8);
    canvas.drawCircle(Offset.zero, currentSize * 0.4, _fillPaint);
  }

  void _drawPollen(Canvas canvas, SummerParticle p) {
    final currentSize = p.getCurrentSize();

    // Мягкое свечение
    final gradient = RadialGradient(
      colors: [
        p.color.withOpacity(p.opacity * 0.8),
        p.color.withOpacity(p.opacity * 0.4),
        p.color.withOpacity(0),
      ],
    );

    _fillPaint.shader = gradient.createShader(
      Rect.fromCircle(center: Offset.zero, radius: currentSize * 1.5),
    );

    canvas.drawCircle(Offset.zero, currentSize * 1.5, _fillPaint);
    _fillPaint.shader = null;

    // Центр
    _fillPaint.color = p.color.withOpacity(p.opacity);
    canvas.drawCircle(Offset.zero, currentSize * 0.6, _fillPaint);
  }

  void _drawSparkle(Canvas canvas, SummerParticle p) {
    final currentSize = p.getCurrentSize();

    _strokePaint.color = p.color.withOpacity(p.opacity * 0.8);
    _strokePaint.strokeWidth = currentSize * 0.15;

    // Четыре луча звезды
    final rays = [
      [Offset(0, -currentSize), Offset(0, currentSize)],
      [Offset(-currentSize, 0), Offset(currentSize, 0)],
      [Offset(-currentSize * 0.7, -currentSize * 0.7), Offset(currentSize * 0.7, currentSize * 0.7)],
      [Offset(currentSize * 0.7, -currentSize * 0.7), Offset(-currentSize * 0.7, currentSize * 0.7)],
    ];

    for (final ray in rays) {
      canvas.drawLine(ray[0], ray[1], _strokePaint);
    }

    // Яркий центр
    _fillPaint.color = p.color.withOpacity(p.opacity);
    canvas.drawCircle(Offset.zero, currentSize * 0.3, _fillPaint);
  }

  @override
  bool shouldRepaint(covariant SummerParticlePainter oldDelegate) => true;
}