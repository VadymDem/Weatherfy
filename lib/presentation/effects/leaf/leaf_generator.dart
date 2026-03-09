import 'dart:math';
import 'package:flutter/material.dart';

import 'leaf.dart';

List<Leaf> generateLeaves(int count, double canvasWidth, double canvasHeight) {
  final Random random = Random();
  final colors = [
    Color(0xFFD2691E), // chocolate
    Color(0xFFFF8C00), // dark orange
    Color(0xFFB22222), // firebrick
    Color(0xFFCD853F), // peru
    Color(0xFF8B4513), // saddle brown
  ];

  return List.generate(count, (_) {
    return Leaf(
      x: random.nextDouble() * canvasWidth,
      y: random.nextDouble() * canvasHeight,
      size: random.nextDouble() * 10 + 6,
      fallSpeed: random.nextDouble() * 1.2 + 0.6,
      windStrength: random.nextDouble() * 1.5 + 0.5,
      rotationSpeed: (random.nextDouble() - 0.5) * 0.04,
      angle: random.nextDouble() * pi * 2,
      phase: random.nextDouble() * pi * 2,
      color: colors[random.nextInt(colors.length)],
    );
  });
}
