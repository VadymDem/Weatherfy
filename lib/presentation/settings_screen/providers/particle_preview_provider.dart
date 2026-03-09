import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme/app_theme.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'package:weatherfy/core/theme_provider.dart';
import 'package:weatherfy/presentation/effects/leaf/leaf.dart';
import 'package:weatherfy/presentation/effects/snow/snowflake.dart';
import 'package:weatherfy/presentation/effects/summer/summer_particle.dart' as summer;

enum PreviewParticleType { leaf, snow, summerParticle }

class ParticlePreviewState {
  final List<dynamic> particles;
  final PreviewParticleType type;
  final int frameCount;

  ParticlePreviewState({
    required this.particles,
    required this.type,
    this.frameCount = 0,
  });

  ParticlePreviewState copyWith({
    List<dynamic>? particles,
    PreviewParticleType? type,
    int? frameCount,
  }) {
    return ParticlePreviewState(
      particles: particles ?? this.particles,
      type: type ?? this.type,
      frameCount: frameCount ?? this.frameCount,
    );
  }
}

class ParticlePreviewNotifier extends StateNotifier<ParticlePreviewState> {
  final Ref ref;
  final Random _random = Random();
  Ticker? _ticker;

  ParticlePreviewNotifier(this.ref)
      : super(ParticlePreviewState(
    particles: [],
    type: PreviewParticleType.leaf,
  ));

  void startAnimation() {
    if (_ticker != null && _ticker!.isActive) return;

    _ticker?.dispose();

    _ticker = Ticker((elapsed) {
      state = state.copyWith(frameCount: state.frameCount + 1);
    });

    if (state.particles.isEmpty) {
      _generateParticles();
    }

    _ticker!.start();
  }

  void stopAnimation() {
    _ticker?.stop();
    _ticker?.dispose();
    _ticker = null;
  }

  void regenerateParticles() {
    _generateParticles();
  }

  void _generateParticles() {
    final theme = ref.read(themeProvider);
    final settings = ref.read(particleSettingsProvider);
    final type = _getParticleType(theme);

    final particles = List.generate(settings.count, (_) {
      switch (type) {
        case PreviewParticleType.leaf:
          return Leaf(
            x: _random.nextDouble() * 200,
            y: _random.nextDouble() * 100,
            size: settings.size,
            fallSpeed: settings.speed * (0.3 + _random.nextDouble() * 0.4),
            windStrength: _random.nextDouble() * 1.0,
            rotationSpeed: (_random.nextDouble() - 0.5) * 0.04,
            angle: _random.nextDouble() * pi * 2,
            phase: _random.nextDouble() * pi * 2,
            color: _getLeafColor(theme),
          );
        case PreviewParticleType.snow:
          return Snowflake(
            x: _random.nextDouble() * 200,
            y: _random.nextDouble() * 100,
            radius: _random.nextDouble() * settings.size + 0.5,
            speed: _random.nextDouble() * settings.speed + 0.2,
            amplitude: _random.nextDouble() * 0.6 + 0.2,
            frequency: _random.nextDouble() * 0.03 + 0.01,
            phase: _random.nextDouble() * pi * 2,
          );
        case PreviewParticleType.summerParticle:
          return _createSummerParticle(settings);
      }
    });

    state = ParticlePreviewState(
      particles: particles,
      type: type,
      frameCount: state.frameCount,
    );
  }

  summer.SummerParticle _createSummerParticle(ParticleSettings settings) {
    // Распределение типов для превью
    final typeRoll = _random.nextDouble();
    final summer.ParticleType particleType;
    final List<Color> colors;
    final double sizeMultiplier;
    final double speedMultiplier;

    if (typeRoll < 0.4) {
      // Солнечные блики
      particleType = summer.ParticleType.sun;
      colors = [
        const Color(0xFFFFFACD),
        const Color(0xFFFFE4B5),
        const Color(0xFFFFD700),
        const Color(0xFFFFA500),
      ];
      sizeMultiplier = 2.5;
      speedMultiplier = 0.15;
    } else if (typeRoll < 0.7) {
      // Пыльца
      particleType = summer.ParticleType.pollen;
      colors = [
        const Color(0xFFFFFAF0),
        const Color(0xFFFFF8DC),
        const Color(0xFFFFFFE0),
      ];
      sizeMultiplier = 0.8;
      speedMultiplier = 0.25;
    } else {
      // Искорки
      particleType = summer.ParticleType.sparkle;
      colors = [
        const Color(0xFFFFFFFF),
        const Color(0xFFF0F8FF),
        const Color(0xFFFFFAFA),
      ];
      sizeMultiplier = 1.2;
      speedMultiplier = 0.3;
    }

    return summer.SummerParticle(
      x: _random.nextDouble() * 200,
      y: _random.nextDouble() * 100,
      size: settings.size * sizeMultiplier * (0.7 + _random.nextDouble() * 0.6),
      speed: settings.speed * speedMultiplier * (0.5 + _random.nextDouble() * 1.5),
      driftX: (_random.nextDouble() - 0.5) * 1.5,
      driftY: (_random.nextDouble() - 0.5) * 1.5,
      rotationSpeed: (_random.nextDouble() - 0.5) * 0.02,
      phase: _random.nextDouble() * pi * 2,
      color: colors[_random.nextInt(colors.length)],
      type: particleType,
      rotation: _random.nextDouble() * pi * 2,
      pulsePhase: _random.nextDouble() * pi * 2,
      pulseSpeed: 0.03 + _random.nextDouble() * 0.04,
      pulseAmplitude: particleType == summer.ParticleType.sparkle ? 0.5 : 0.2,
      opacityPhase: _random.nextDouble() * pi * 2,
      opacitySpeed: 0.01 + _random.nextDouble() * 0.03,
      flutterPhase: _random.nextDouble() * pi * 2,
      flutterAmplitude: 1.0 + _random.nextDouble() * 2.0,
    );
  }

  PreviewParticleType _getParticleType(AppTheme theme) {
    switch (theme) {
      case AppTheme.winter:
        return PreviewParticleType.snow;
      case AppTheme.summer:
        return PreviewParticleType.summerParticle;
      case AppTheme.autumn:
      case AppTheme.spring:
      default:
        return PreviewParticleType.leaf;
    }
  }

  Color _getLeafColor(AppTheme theme) {
    switch (theme) {
      case AppTheme.autumn:
        return [
          const Color(0xFFD2691E),
          const Color(0xFFFF8C00),
          const Color(0xFFB22222),
          const Color(0xFFCD853F),
          const Color(0xFF8B4513),
        ][_random.nextInt(5)];
      case AppTheme.spring:
        return [
          const Color(0xFFC1E1C1),
          const Color(0xFFB5E8B5),
          const Color(0xFFFFE680),
          const Color(0xFFD4F1D4),
          const Color(0xFFFFFACD),
        ][_random.nextInt(5)];
      default:
        return Colors.orange.shade700;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}

final particlePreviewProvider =
StateNotifierProvider<ParticlePreviewNotifier, ParticlePreviewState>((ref) {
  return ParticlePreviewNotifier(ref);
});