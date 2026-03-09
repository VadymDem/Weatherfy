import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/theme_provider.dart';
import 'package:weatherfy/core/theme/app_theme.dart';
import 'package:weatherfy/presentation/cache_debug_screen.dart';
import 'package:weatherfy/presentation/settings_screen/particle_settings/particle_settings_title.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    // 🔥 Проверяем, является ли тема сезонной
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
          // Тема приложения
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
          const Divider(),

          // Остальные настройки
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Язык'),
            subtitle: const Text('Русский'),
            onTap: () {
              // Ваша логика смены языка
            },
          ),
          ListTile(
            leading: const Icon(Icons.thermostat),
            title: const Text('Единицы измерения'),
            subtitle: const Text('Цельсий'),
            onTap: () {
              // Ваша логика смены единиц
            },
          ),
          const Divider(),

          // Раздел "Разработчикам"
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

          // Информация о приложении
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('О приложении'),
            subtitle: const Text('Версия 1.0.0'),
            onTap: () {
              // Показать информацию о приложении
            },
          ),
        ],
      ),
    );
  }

  IconData _getThemeIcon(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:
        return Icons.light_mode;
      case AppTheme.dark:
        return Icons.dark_mode;
      case AppTheme.winter:
        return Icons.ac_unit;
      case AppTheme.spring:
        return Icons.eco;
      case AppTheme.summer:
        return Icons.wb_sunny;
      case AppTheme.autumn:
        return Icons.spa;
    }
  }
}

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
              child: Text(
                'Основные',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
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
              child: Text(
                'Сезонные',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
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