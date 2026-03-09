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
  bool _isExpanded = false; // 🔥 Отслеживаем состояние ExpansionTile

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(particleSettingsProvider);

    // Синхронизируем состояние показа контролов с настройками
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
        // 🔥 Отслеживаем раскрытие/сворачивание
        setState(() => _isExpanded = expanded);
      },
      leading: Icon(
        Icons.ac_unit,
        color: settings.enabled
            ? Theme.of(context).colorScheme.primary
            : Colors.grey,
      ),
      title: const Text('Эффекты частиц'),
      subtitle: Text(
        settings.enabled
            ? 'Вкл. • Скорость: ${settings.speed.toStringAsFixed(1)}, Кол-во: ${settings.count}, Размер: ${settings.size.toStringAsFixed(1)}'
            : 'Отключены',
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Переключатель ВКЛ/ВЫКЛ
              Row(
                children: [
                  const Text('Включить эффекты'),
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
                    // Скорость
                    Row(
                      children: [
                        const Text('Скорость'),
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

                    // Количество
                    Row(
                      children: [
                        const Text('Количество'),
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

                    // Размер
                    Row(
                      children: [
                        const Text('Размер'),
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

                    // 🔥 Превью — передаём состояние раскрытия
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