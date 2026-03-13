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

    ref.listen(navigationRequestProvider, (previous, next) {
      if (next != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _handleScrollToCity(next.city);
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода в городах'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAllWeather,
            tooltip: 'Обновить всё',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: citiesAsync.when(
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
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: cities.length,
              itemBuilder: (context, index) =>
                  WeatherCard(city: cities[index]),
            ),
          );
        },
      ),
    );
  }

  void _handleScrollToCity(City city) {
    ref.read(cityListProvider).whenData((cities) {
      final index = cities.indexWhere((c) => c.id == city.id);
      if (index != -1 && _scrollController.hasClients) {
        _scrollController.animateTo(
          index * 100.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _refreshAllWeather() async {
    ref.read(cityListProvider).whenData((cities) {
      for (final city in cities) {
        final args = (cityId: city.id, lat: city.lat, lon: city.lon);
        ref.read(weatherNotifierProvider(args).notifier).refresh();
      }
    });
  }
}