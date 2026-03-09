import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme/particle_settings.dart';
import 'package:weatherfy/presentation/effects/snow/snow_painter.dart';
import 'package:weatherfy/presentation/effects/snow/snowflake.dart';

class SnowOverlay extends ConsumerStatefulWidget {
  const SnowOverlay({super.key});

  @override
  ConsumerState<SnowOverlay> createState() => _SnowOverlayState();
}

class _SnowOverlayState extends ConsumerState<SnowOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  List<Snowflake> _flakes = [];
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
    // Получаем актуальные настройки — это триггер перестройки
    final settings = ref.watch(particleSettingsProvider);
    final size = MediaQuery.of(context).size;

    // Пересоздаём снежинки при изменении настроек или размера экрана
    if (_lastSettings != settings || _lastSize != size) {
      _lastSettings = settings;
      _lastSize = size;
      _recreateFlakes(settings, size);
    }

    return IgnorePointer(
      child: CustomPaint(
        painter: SnowPainter(_flakes),
        size: size,
      ),
    );
  }

  void _recreateFlakes(ParticleSettings settings, Size size) {
    _flakes = List.generate(settings.count, (_) {
      return Snowflake(
        x: _random.nextDouble() * size.width,
        y: _random.nextDouble() * size.height,
        radius: _random.nextDouble() * settings.size + 0.5,
        // ✅ Скорость пропорциональна настройкам, но с минимальным порогом
        speed: 0.1 + _random.nextDouble() * settings.speed,
        amplitude: _random.nextDouble() * 0.6 + 0.2,
        frequency: _random.nextDouble() * 0.03 + 0.01,
        phase: _random.nextDouble() * pi * 2,
      );
    });
  }
}