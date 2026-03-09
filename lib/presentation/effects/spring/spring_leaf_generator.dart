import 'dart:math';
import 'package:flutter/material.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'package:weatherfy/presentation/effects/leaf/leaf.dart';

List<Leaf> generateSpringLeaves(int count, double canvasWidth, double canvasHeight, ParticleSettings settings) {
  final random = Random();
  final colors = [
    const Color(0xFF90EE90), // Light Green
    const Color(0xFF7FFF00), // Chartreuse
    const Color(0xFFADFF2F), // Green Yellow
    const Color(0xFF32CD32), // Lime Green
    const Color(0xFF00FF00), // Lime
  ];

  return List.generate(count, (_) {
    return Leaf(
      x: random.nextDouble() * canvasWidth,
      y: random.nextDouble() * canvasHeight,
      size: settings.size, // ← берём из настроек!
      fallSpeed: settings.speed * (0.2 + random.nextDouble() * 0.4), // медленнее, чем осень
      windStrength: random.nextDouble() * 0.8 + 0.2, // слабее ветер
      rotationSpeed: (random.nextDouble() - 0.5) * 0.02, // медленнее вращение
      angle: random.nextDouble() * pi * 2,
      phase: random.nextDouble() * pi * 2,
      color: colors[random.nextInt(colors.length)],
    );
  });
}