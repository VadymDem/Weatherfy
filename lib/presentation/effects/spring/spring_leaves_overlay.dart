import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'package:weatherfy/presentation/effects/leaf/leaf.dart';
import 'package:weatherfy/presentation/effects/leaf/leaf_painter.dart'; // используем общий LeafPainter!

class SpringLeavesOverlay extends ConsumerStatefulWidget {
  const SpringLeavesOverlay({super.key});

  @override
  ConsumerState<SpringLeavesOverlay> createState() => _SpringLeavesOverlayState();
}

class _SpringLeavesOverlayState extends ConsumerState<SpringLeavesOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  List<Leaf> _leaves = [];
  final Random _random = Random();

  ParticleSettings? _lastSettings;
  Size? _lastSize;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(particleSettingsProvider);
    final size = MediaQuery.of(context).size;

    if (_lastSettings != settings || _lastSize != size) {
      _lastSettings = settings;
      _lastSize = size;
      _recreateLeaves(settings, size);
    }

    return IgnorePointer(
      child: CustomPaint(
        painter: LeafPainter(_leaves), // ← тот же самый LeafPainter!
        size: size,
      ),
    );
  }

  void _recreateLeaves(ParticleSettings settings, Size size) {
    // Генерируем весенние листья
    _leaves = List.generate(settings.count, (_) {
      return Leaf(
        x: _random.nextDouble() * size.width,
        y: _random.nextDouble() * size.height,
        size: settings.size,
        fallSpeed: settings.speed * (0.2 + _random.nextDouble() * 0.4),
        windStrength: _random.nextDouble() * 0.8 + 0.2,
        rotationSpeed: (_random.nextDouble() - 0.5) * 0.02,
        angle: _random.nextDouble() * pi * 2,
        phase: _random.nextDouble() * pi * 2,
        color: [
          const Color(0xFFC1E1C1), // Soft Mint Green (пастельный)
          const Color(0xFFB5E8B5), // Light Spring Green
          const Color(0xFFFFE680), // Pale Yellow (нежный жёлтый)
          const Color(0xFFD4F1D4), // Very Light Green
          const Color(0xFFFFFACD), // Lemon Chiffon (очень светлый жёлтый)
        ][_random.nextInt(5)],
      );
    });
  }
}