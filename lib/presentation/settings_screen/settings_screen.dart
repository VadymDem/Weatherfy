import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/theme_provider.dart';
import 'package:weatherfy/core/theme/app_theme.dart';
import 'package:weatherfy/core/temp_unit_provider.dart';
import 'package:weatherfy/presentation/cache_debug_screen.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/repository_providers.dart';
import 'package:weatherfy/presentation/settings_screen/particle_settings/particle_settings_title.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final citiesAsync = ref.watch(cityListProvider);
    final tempUnit = ref.watch(tempUnitProvider);

    final isSeasonalTheme = currentTheme == AppTheme.winter ||
        currentTheme == AppTheme.autumn ||
        currentTheme == AppTheme.spring ||
        currentTheme == AppTheme.summer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          // ─── Тема ──────────────────────────────────────────────────────────
          ListTile(
            leading: Icon(
              _getThemeIcon(currentTheme),
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Тема приложения'),
            subtitle: Text(currentTheme.nameLocalized),
            onTap: () async {
              final selected = await showDialog<AppTheme>(
                context: context,
                builder: (context) => const ThemeSelectorDialog(),
              );
              if (selected != null) {
                ref.read(themeProvider.notifier).setTheme(selected);
              }
            },
          ),
          const Divider(),
          if (isSeasonalTheme) const ParticleSettingsTile(),
          if (isSeasonalTheme) const Divider(),

          // ─── Домашний город ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Домашний город',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          citiesAsync.when(
            loading: () => const ListTile(
              leading: Icon(Icons.home_outlined),
              title: Text('Загрузка...'),
            ),
            error: (_, __) => const ListTile(
              leading: Icon(Icons.home_outlined),
              title: Text('Ошибка загрузки городов'),
            ),
            data: (cities) {
              if (cities.isEmpty) {
                return const ListTile(
                  leading: Icon(Icons.home_outlined),
                  title: Text('Нет добавленных городов'),
                  subtitle: Text('Добавьте город чтобы выбрать домашний'),
                );
              }

              final homeCity = cities.firstWhere(
                    (c) => c.isHome,
                orElse: () => cities.first,
              );

              return ListTile(
                leading: Icon(
                  Icons.home,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Основной город'),
                subtitle: Text('${homeCity.name}, ${homeCity.country}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final selected = await showDialog(
                    context: context,
                    builder: (context) => _HomeCityDialog(cities: cities),
                  );
                  if (selected != null) {
                    final repo = ref.read(cityRepositoryProvider);
                    await repo.setHomeCity(selected);
                    ref.invalidate(cityListProvider);
                  }
                },
              );
            },
          ),
          const Divider(),

          // ─── Прочее ────────────────────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Язык'),
            subtitle: const Text('Русский'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.thermostat),
            title: const Text('Единицы измерения'),
            subtitle: Text(tempUnit.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await showDialog<TempUnit>(
                context: context,
                builder: (context) => _TempUnitDialog(current: tempUnit),
              );
              if (selected != null) {
                ref.read(tempUnitProvider.notifier).setUnit(selected);
              }
            },
          ),
          const Divider(),

          // ─── Разработчикам ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Разработчикам',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bug_report, color: Colors.orange),
            title: const Text('Отладка кеша'),
            subtitle: const Text('Информация о кешированных данных'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CacheDebugScreen()),
              );
            },
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('О приложении'),
            subtitle: const Text('Версия 1.0.2'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  IconData _getThemeIcon(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:  return Icons.light_mode;
      case AppTheme.dark:   return Icons.dark_mode;
      case AppTheme.winter: return Icons.ac_unit;
      case AppTheme.spring: return Icons.eco;
      case AppTheme.summer: return Icons.wb_sunny;
      case AppTheme.autumn: return Icons.spa;
    }
  }
}

// ─── Диалог выбора единиц температуры ────────────────────────────────────────

class _TempUnitDialog extends StatelessWidget {
  final TempUnit current;

  const _TempUnitDialog({required this.current});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.thermostat, size: 22),
          SizedBox(width: 8),
          Text('Единицы измерения'),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: TempUnit.values.map((unit) {
          final isSelected = unit == current;
          return ListTile(
            title: Text(unit.label),
            subtitle: Text(unit == TempUnit.celsius ? 'Пример: 20°C' : 'Пример: 68°F'),
            trailing: isSelected
                ? Icon(Icons.check_circle,
                color: Theme.of(context).colorScheme.primary)
                : const Icon(Icons.circle_outlined, color: Colors.grey),
            onTap: () => Navigator.pop(context, unit),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
      ],
    );
  }
}

// ─── Диалог выбора домашнего города ──────────────────────────────────────────

class _HomeCityDialog extends StatelessWidget {
  final List cities;

  const _HomeCityDialog({required this.cities});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.home, size: 22),
          SizedBox(width: 8),
          Text('Основной город'),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: cities.length,
          itemBuilder: (context, index) {
            final city = cities[index];
            return ListTile(
              leading: Icon(
                city.isHome ? Icons.home : Icons.location_on_outlined,
                color: city.isHome
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              title: Text(city.name),
              subtitle: Text(city.country),
              trailing: city.isHome
                  ? Icon(Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary)
                  : const Icon(Icons.circle_outlined, color: Colors.grey),
              onTap: () => Navigator.pop(context, city.id),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
      ],
    );
  }
}

// ─── Диалог выбора темы ───────────────────────────────────────────────────────

class ThemeSelectorDialog extends ConsumerWidget {
  const ThemeSelectorDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    return AlertDialog(
      title: const Text('Выберите тему'),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Основные',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey)),
            ),
            _ThemeOption(
              theme: AppTheme.light,
              title: 'Светлая',
              subtitle: 'Классическая светлая тема',
              icon: Icons.light_mode,
              color: Colors.blue,
              isSelected: currentTheme == AppTheme.light,
              onTap: () => Navigator.pop(context, AppTheme.light),
            ),
            _ThemeOption(
              theme: AppTheme.dark,
              title: 'Тёмная',
              subtitle: 'Энергосберегающая тёмная тема',
              icon: Icons.dark_mode,
              color: Colors.blue.shade400,
              isSelected: currentTheme == AppTheme.dark,
              onTap: () => Navigator.pop(context, AppTheme.dark),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Text('Сезонные',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey)),
            ),
            _ThemeOption(
              theme: AppTheme.winter,
              title: 'Зима',
              subtitle: 'Холодные синие оттенки',
              icon: Icons.ac_unit,
              color: Colors.lightBlue.shade300,
              isSelected: currentTheme == AppTheme.winter,
              onTap: () => Navigator.pop(context, AppTheme.winter),
            ),
            _ThemeOption(
              theme: AppTheme.spring,
              title: 'Весна',
              subtitle: 'Свежие зелёные тона',
              icon: Icons.eco,
              color: Colors.green,
              isSelected: currentTheme == AppTheme.spring,
              onTap: () => Navigator.pop(context, AppTheme.spring),
            ),
            _ThemeOption(
              theme: AppTheme.summer,
              title: 'Лето',
              subtitle: 'Яркие солнечные цвета',
              icon: Icons.wb_sunny,
              color: Colors.orange,
              isSelected: currentTheme == AppTheme.summer,
              onTap: () => Navigator.pop(context, AppTheme.summer),
            ),
            _ThemeOption(
              theme: AppTheme.autumn,
              title: 'Осень',
              subtitle: 'Тёплые осенние тона',
              icon: Icons.spa,
              color: Colors.deepOrange.shade700,
              isSelected: currentTheme == AppTheme.autumn,
              onTap: () => Navigator.pop(context, AppTheme.autumn),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final AppTheme theme;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: color)
          : const Icon(Icons.circle_outlined, color: Colors.grey),
      onTap: onTap,
    );
  }
}