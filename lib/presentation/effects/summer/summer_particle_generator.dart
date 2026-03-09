import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'summer_particle.dart';

List<SummerParticle> generateSummerParticles(
    int count,
    double canvasWidth,
    double canvasHeight,
    ParticleSettings settings,
    ) {
  final random = math.Random();
  final particles = <SummerParticle>[];

  // Распределение по типам частиц
  final sunCount = (count * 0.4).round();
  final pollenCount = (count * 0.4).round();
  final sparkleCount = count - sunCount - pollenCount;

  // Цветовые палитры для разных типов
  final sunColors = [
    const Color(0xFFFFFACD), // Lemon Chiffon
    const Color(0xFFFFE4B5), // Moccasin
    const Color(0xFFFFD700), // Gold
    const Color(0xFFFFA500), // Orange
  ];

  final pollenColors = [
    const Color(0xFFFFFAF0), // Floral White
    const Color(0xFFFFF8DC), // Cornsilk
    const Color(0xFFFFFFE0), // Light Yellow
  ];

  final sparkleColors = [
    const Color(0xFFFFFFFF), // White
    const Color(0xFFF0F8FF), // Alice Blue
    const Color(0xFFFFFAFA), // Snow
  ];

  // Генерация солнечных бликов (увеличим размер для лучшего эффекта)
  for (var i = 0; i < sunCount; i++) {
    particles.add(_createParticle(
      random,
      canvasWidth,
      canvasHeight,
      settings,
      ParticleType.sun,
      sunColors,
      sizeMultiplier: 3.0,
      speedMultiplier: 0.12,
    ));
  }

  // Генерация пыльцы
  for (var i = 0; i < pollenCount; i++) {
    particles.add(_createParticle(
      random,
      canvasWidth,
      canvasHeight,
      settings,
      ParticleType.pollen,
      pollenColors,
      sizeMultiplier: 0.8,
      speedMultiplier: 0.25,
    ));
  }

  // Генерация искорок
  for (var i = 0; i < sparkleCount; i++) {
    particles.add(_createParticle(
      random,
      canvasWidth,
      canvasHeight,
      settings,
      ParticleType.sparkle,
      sparkleColors,
      sizeMultiplier: 1.2,
      speedMultiplier: 0.3,
    ));
  }

  return particles;
}

SummerParticle _createParticle(
    math.Random random,
    double canvasWidth,
    double canvasHeight,
    ParticleSettings settings,
    ParticleType type,
    List<Color> colors, {
      double sizeMultiplier = 1.0,
      double speedMultiplier = 1.0,
    }) {
  return SummerParticle(
    x: random.nextDouble() * canvasWidth,
    y: random.nextDouble() * canvasHeight,
    size: settings.size * sizeMultiplier * (0.7 + random.nextDouble() * 0.6),
    speed: settings.speed * speedMultiplier * (0.5 + random.nextDouble() * 1.5),
    driftX: (random.nextDouble() - 0.5) * 1.5,
    driftY: (random.nextDouble() - 0.5) * 1.5,
    rotationSpeed: (random.nextDouble() - 0.5) * 0.02,
    phase: random.nextDouble() * math.pi * 2,
    color: colors[random.nextInt(colors.length)],
    type: type,
    rotation: random.nextDouble() * math.pi * 2,
    pulsePhase: random.nextDouble() * math.pi * 2,
    pulseSpeed: 0.03 + random.nextDouble() * 0.04,
    pulseAmplitude: type == ParticleType.sparkle ? 0.5 : 0.2,
    opacityPhase: random.nextDouble() * math.pi * 2,
    opacitySpeed: 0.01 + random.nextDouble() * 0.03,
    flutterPhase: random.nextDouble() * math.pi * 2,
    flutterAmplitude: 1.0 + random.nextDouble() * 2.0,
  );
}