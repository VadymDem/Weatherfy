import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/particle_settings_provider.dart';
import 'package:weatherfy/core/theme/app_theme.dart';
import 'package:weatherfy/core/theme_provider.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/app_shell_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/city_list_screen.dart';
import 'package:weatherfy/presentation/effects/leaf/autumn_leaves_overlay.dart';
import 'package:weatherfy/presentation/effects/snow/snow_overlay.dart';
import 'package:weatherfy/presentation/effects/spring/spring_leaves_overlay.dart';
import 'package:weatherfy/presentation/effects/summer/summer_overlay.dart';
import 'package:weatherfy/presentation/overlay_transition.dart';
import 'package:weatherfy/presentation/recommendation_screen/recommendation_screen.dart';
import 'package:weatherfy/presentation/settings_screen/settings_screen.dart';
import 'package:weatherfy/presentation/weather_screen/weather_screen.dart';
import 'package:weatherfy/presentation/weather_screen/widgets/weather_detail_modal.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    ref.read(currentPageProvider.notifier).state = index;
  }

  // Метод теперь в корне класса
  void _showWeatherModalFromShell(BuildContext context, City city) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WeatherDetailModal(city: city),
    ).then((_) {
      // Важно: обнуляем запрос ТОЛЬКО после закрытия модалки
      ref.read(navigationRequestProvider.notifier).state = null;
    });
  }

  void _onNavTap(int index) {
    if (index == 0) { // Настройки
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
    } else if (index == 1) { // Возврат на список городов (индекс 0 в PageView)
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = ref.watch(themeProvider);
    final particleSettings = ref.watch(particleSettingsProvider);
    final isEffectsEnabled = particleSettings.enabled;

    // Централизованный слушатель навигации
    ref.listen<NavigationRequest?>(navigationRequestProvider, (previous, request) {
      if (request != null) {
        // 1. Переходим на экран WeatherScreen (индекс 1)
        _pageController.animateToPage(
          1,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );

        // 2. Открываем модалку. Используем задержку, чтобы модалка
        // не конфликтовала с анимацией переезда страницы.
        Future.delayed(const Duration(milliseconds: 450), () {
          if (mounted) {
            _showWeatherModalFromShell(context, request.city);
          }
        });
      }
    });

    Widget? currentOverlay;
    if (isEffectsEnabled) {
      if (appTheme == AppTheme.winter) {
        currentOverlay = const SnowOverlay();
      } else if (appTheme == AppTheme.autumn) {
        currentOverlay = const AutumnLeavesOverlay();
      } else if (appTheme == AppTheme.spring) {
        currentOverlay = const SpringLeavesOverlay();
      } else if (appTheme == AppTheme.summer) {
        currentOverlay = const SummerOverlay();
      }
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                CityListScreen(),
                WeatherScreen(),
                RecommendationScreen(),
              ],
            ),
          ),
          OverlayTransition(
            key: ValueKey(appTheme),
            child: currentOverlay ?? const SizedBox.shrink(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomAppBar(
          notchMargin: 8,
          elevation: 0,
          color: Theme.of(context).colorScheme.surface,
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _onNavTap(0),
                icon: const Icon(Icons.settings, size: 28),
                color: Theme.of(context).iconTheme.color,
                tooltip: 'Настройки',
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _onNavTap(1),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 32, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}