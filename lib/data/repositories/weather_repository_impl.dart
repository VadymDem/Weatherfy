import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/data/data_sources/remote_weather_datasource.dart';
import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/domain/repositories/weather_repository.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final RemoteWeatherDataSource remote;
  final DiskCacheManager cache;

  WeatherRepositoryImpl(this.remote, this.cache);

  final Set<String> _offlineLoggedCities = {};

  Future<bool> get _hasInternet async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<Weather> getWeatherByCoords({
    required String cityId,
    required double lat,
    required double lon,
    bool forceRefresh = false,
  }) async {
    print('🌐 Repository: cityId=$cityId, forceRefresh=$forceRefresh');

    final cached = await cache.getCachedWeather(cityId);

    if (!forceRefresh && cached != null && cached.isFresh) {
      print('✅ Кеш свіжий (вік: ${cached.age.inMinutes}хв) - повертаємо з кешу');
      return cached.weather;
    }

    final hasInternet = await _hasInternet;

    if (!hasInternet) {
      if (cached != null) {
        if (!_offlineLoggedCities.contains(cityId)) {
          print('📴 ОФФЛАЙН: Використовуємо застарілий кеш (вік: ${cached.age.inMinutes}хв)');
          _offlineLoggedCities.add(cityId);
        }
        return cached.weather;
      } else {
        print('❌ ОФФЛАЙН + немає кешу');
        throw const SocketException('Немає інтернету та кешу');
      }
    }

    try {
      print('🌐 Завантажуємо свіжі дані з API...');

      final weatherModel = await remote.getWeatherByCoords(
        lat,
        lon,
        forceRefresh: forceRefresh,
      );

      await cache.saveWeather(cityId, weatherModel);

      _offlineLoggedCities.remove(cityId);
      print('✅ Дані оновлено з API та збережено в кеш');
      return weatherModel;

    } catch (e) {
      print('❌ Помилка API: $e');

      if (cached != null) {
        print('📦 Використовуємо старий кеш через помилка API (вік: ${cached.age.inMinutes}хв)');
        return cached.weather;
      }

      print('❌ Немає кешу, прокидуємо помилку');
      rethrow;
    }
  }
}