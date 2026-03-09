import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'summer_particle.dart';
import 'summer_particle_generator.dart';
import 'summer_particle_painter.dart';

class SummerOverlay extends ConsumerStatefulWidget {
  const SummerOverlay({super.key});

  @override
  ConsumerState<SummerOverlay> createState() => _SummerOverlayState();
}

class _SummerOverlayState extends ConsumerState<SummerOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  List<SummerParticle> _particles = [];
  final math.Random _random = math.Random();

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
      _recreateParticles(settings, size);
    }

    return IgnorePointer(
      child: CustomPaint(
        painter: SummerParticlePainter(_particles),
        size: size,
      ),
    );
  }

  void _recreateParticles(ParticleSettings settings, Size size) {
    _particles = generateSummerParticles(settings.count, size.width, size.height, settings);
  }
}