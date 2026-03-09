import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/app_shell_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/weather_screen/providers/weather_provider.dart';
import 'package:weatherfy/presentation/weather_screen/widgets/weather_card.dart';

class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(cityListProvider);

    // Оставляем только скролл. Модалку здесь больше не вызываем!
    ref.listen(navigationRequestProvider, (previous, next) {
      if (next != null) {
        // Скроллим с чуть большей задержкой, чтобы страница успела приехать
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _handleScrollToCity(next.city);
        });
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Погода в городах',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _refreshAllWeather(),
                    tooltip: 'Обновить всё',
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Expanded(
                child: citiesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Ошибка: $err')),
                  data: (cities) {
                    if (cities.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Нет городов', style: TextStyle(fontSize: 18)),
                          ],
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: _refreshAllWeather,
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: cities.length,
                        itemBuilder: (context, index) {
                          final city = cities[index];
                          return WeatherCard(city: city);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleScrollToCity(City city) {
    final state = ref.read(cityListProvider);
    state.whenData((cities) {
      final index = cities.indexWhere((c) => c.id == city.id);
      if (index != -1 && _scrollController.hasClients) {
        _scrollController.animateTo(
          index * 100.0, // Высота WeatherCard
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Метод для обновления погоды во всех городах
  Future<void> _refreshAllWeather() async {
    final citiesAsync = ref.read(cityListProvider);

    await citiesAsync.whenData((cities) async {
      print('🔄 Обновление погоды для ${cities.length} городов');

      // Создаем список Future для параллельного обновления
      final refreshFutures = cities.map((city) {
        final args = (cityId: city.id, lat: city.lat, lon: city.lon);
        return ref.read(weatherNotifierProvider(args).notifier).refresh();
      });

      await Future.wait(refreshFutures);
      print('✅ Все данные обновлены');
    });
  }
}