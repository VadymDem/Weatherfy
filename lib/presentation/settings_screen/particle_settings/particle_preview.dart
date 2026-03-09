import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme_provider.dart';
import 'package:weatherfy/core/theme/app_theme.dart';
import 'package:weatherfy/presentation/effects/leaf/leaf.dart';
import 'package:weatherfy/presentation/effects/leaf/leaf_painter.dart';
import 'package:weatherfy/presentation/effects/snow/snow_painter.dart';
import 'package:weatherfy/presentation/effects/snow/snowflake.dart';
import 'package:weatherfy/presentation/effects/summer/summer_particle.dart';
import 'package:weatherfy/presentation/effects/summer/summer_particle_painter.dart';
import 'package:weatherfy/presentation/settings_screen/providers/particle_preview_provider.dart';

class ParticlePreview extends ConsumerStatefulWidget {
  final bool isExpanded;

  const ParticlePreview({
    super.key,
    required this.isExpanded,
  });

  @override
  ConsumerState<ParticlePreview> createState() => _ParticlePreviewState();
}

class _ParticlePreviewState extends ConsumerState<ParticlePreview>
    with SingleTickerProviderStateMixin {
  bool _wasExpanded = false;
  bool _hasStartedAnimation = false;
  bool _needsRegeneration = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
  }

  @override
  void didUpdateWidget(covariant ParticlePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _handleExpansionChange();
  }

  void _handleExpansionChange() {
    if (widget.isExpanded && !_wasExpanded) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted && widget.isExpanded) {
          if (_needsRegeneration) {
            ref.read(particlePreviewProvider.notifier).regenerateParticles();
            _needsRegeneration = false;
          }
          ref.read(particlePreviewProvider.notifier).startAnimation();
          _fadeController.forward(from: 0.0);
          setState(() => _hasStartedAnimation = true);
        }
      });
    } else if (!widget.isExpanded && _wasExpanded) {
      ref.read(particlePreviewProvider.notifier).stopAnimation();
      _fadeController.reverse();
      setState(() => _hasStartedAnimation = false);
    }

    _wasExpanded = widget.isExpanded;
  }

  @override
  void dispose() {
    if (_hasStartedAnimation) {
      ref.read(particlePreviewProvider.notifier).stopAnimation();
    }
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.watch(themeProvider);
    final currentSettings = ref.watch(particleSettingsProvider);
    final previewState = ref.watch(particlePreviewProvider);

    if (widget.isExpanded && !_hasStartedAnimation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isExpanded) {
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted && widget.isExpanded) {
              ref.read(particlePreviewProvider.notifier).regenerateParticles();
              ref.read(particlePreviewProvider.notifier).startAnimation();
              _fadeController.forward(from: 0.0);
              setState(() {
                _hasStartedAnimation = true;
                _wasExpanded = true;
                _needsRegeneration = false;
              });
            }
          });
        }
      });
    }

    ref.listen<AppTheme>(themeProvider, (previous, next) {
      if (previous != next) {
        if (widget.isExpanded) {
          _fadeController.reverse().then((_) {
            if (mounted) {
              ref.read(particlePreviewProvider.notifier).regenerateParticles();
              _fadeController.forward();
            }
          });
        } else {
          _needsRegeneration = true;
        }
      }
    });

    ref.listen(particleSettingsProvider, (previous, next) {
      if (previous != next) {
        if (widget.isExpanded) {
          ref.read(particlePreviewProvider.notifier).regenerateParticles();
        } else {
          _needsRegeneration = true;
        }
      }
    });

    final isSeasonalTheme = currentTheme == AppTheme.winter ||
        currentTheme == AppTheme.autumn ||
        currentTheme == AppTheme.spring ||
        currentTheme == AppTheme.summer;

    if (!currentSettings.enabled || !isSeasonalTheme || !widget.isExpanded) {
      return const SizedBox(height: 100);
    }

    return SizedBox(
      height: 100,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: IgnorePointer(
          child: ClipRect(
            child: CustomPaint(
              painter: _getPainter(previewState.type, previewState.particles),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }

  CustomPainter _getPainter(PreviewParticleType type, List<dynamic> particles) {
    switch (type) {
      case PreviewParticleType.leaf:
        return LeafPainter(particles.cast<Leaf>());
      case PreviewParticleType.snow:
        return SnowPainter(particles.cast<Snowflake>());
      case PreviewParticleType.summerParticle:
        return SummerParticlePainter(particles.cast<SummerParticle>());
    }
  }
}