import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'leaf.dart';
import 'leaf_painter.dart';

class AutumnLeavesOverlay extends ConsumerStatefulWidget {
  const AutumnLeavesOverlay({super.key});

  @override
  ConsumerState<AutumnLeavesOverlay> createState() => _AutumnLeavesOverlayState();
}

class _AutumnLeavesOverlayState extends ConsumerState<AutumnLeavesOverlay>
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
        painter: LeafPainter(_leaves),
        size: size,
      ),
    );
  }

  void _recreateLeaves(ParticleSettings settings, Size size) {
    _leaves = List.generate(settings.count, (_) {
      final baseSpeed = settings.speed;
      return Leaf(
        x: _random.nextDouble() * size.width,
        y: _random.nextDouble() * size.height,
        size: settings.size,
        fallSpeed: baseSpeed * (0.3 + _random.nextDouble() * 0.7),
        windStrength: _random.nextDouble() * 1.5,
        rotationSpeed: (_random.nextDouble() - 0.5) * 0.04,
        angle: _random.nextDouble() * pi * 2,
        phase: _random.nextDouble() * pi * 2,
        color: [
          const Color(0xFFD2691E),
          const Color(0xFFFF8C00),
          const Color(0xFFB22222),
          const Color(0xFFCD853F),
          const Color(0xFF8B4513),
        ][_random.nextInt(5)],
      );
    });
  }
}