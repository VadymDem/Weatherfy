import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/presentation/settings_screen/particle_settings/particle_preview.dart';

class ParticleSettingsTile extends ConsumerStatefulWidget {
  const ParticleSettingsTile({super.key});

  @override
  ConsumerState<ParticleSettingsTile> createState() => _ParticleSettingsTileState();
}

class _ParticleSettingsTileState extends ConsumerState<ParticleSettingsTile> {
  bool _showControls = false;
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(particleSettingsProvider);

    if (settings.enabled && !_showControls) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) {
          setState(() => _showControls = true);
        }
      });
    } else if (!settings.enabled && _showControls) {
      setState(() => _showControls = false);
    }

    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      onExpansionChanged: (expanded) {
        setState(() => _isExpanded = expanded);
      },
      leading: Icon(
        Icons.ac_unit,
        color: settings.enabled
            ? Theme.of(context).colorScheme.primary
            : Colors.grey,
      ),
      title: const Text('Ефекти частинок'),
      subtitle: Text(
        settings.enabled
            ? 'Увімк. • Швидкість: ${settings.speed.toStringAsFixed(1)}, Кількість: ${settings.count}, Розмір: ${settings.size.toStringAsFixed(1)}'
            : 'Вимкнено',
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Увімкнути ефекти'),
                  const Spacer(),
                  Switch(
                    value: settings.enabled,
                    activeColor: Theme.of(context).colorScheme.primary,
                    activeTrackColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                    inactiveThumbColor: Theme.of(context).disabledColor,
                    inactiveTrackColor: Theme.of(context).dividerColor,
                    onChanged: (value) {
                      ref
                          .read(particleSettingsProvider.notifier)
                          .update(enabled: value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOutCubic,
                child: _showControls
                    ? Column(
                  children: [
                    Row(
                      children: [
                        const Text('Швидкість'),
                        Expanded(
                          child: Slider(
                            min: 0.2,
                            max: 3.0,
                            divisions: 28,
                            value: settings.speed,
                            onChanged: (value) {
                              ref
                                  .read(particleSettingsProvider.notifier)
                                  .update(speed: value);
                            },
                          ),
                        ),
                        Text(settings.speed.toStringAsFixed(1)),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Text('Кількість'),
                        Expanded(
                          child: Slider(
                            min: 10,
                            max: 200,
                            divisions: 19,
                            value: settings.count.toDouble(),
                            onChanged: (value) {
                              ref
                                  .read(particleSettingsProvider.notifier)
                                  .update(count: value.toInt());
                            },
                          ),
                        ),
                        Text(settings.count.toString()),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Text('Розмір'),
                        Expanded(
                          child: Slider(
                            min: 2.0,
                            max: 20.0,
                            divisions: 18,
                            value: settings.size,
                            onChanged: (value) {
                              ref
                                  .read(particleSettingsProvider.notifier)
                                  .update(size: value);
                            },
                          ),
                        ),
                        Text(settings.size.toStringAsFixed(1)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    ParticlePreview(
                      isExpanded: _isExpanded && settings.enabled,
                    ),
                  ],
                )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}