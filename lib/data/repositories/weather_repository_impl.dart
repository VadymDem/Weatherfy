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
      print('✅ Кеш свежий (возраст: ${cached.age.inMinutes}м) - возвращаем из кеша');
      return cached.weather;
    }

    final hasInternet = await _hasInternet;

    if (!hasInternet) {
      if (cached != null) {
        if (!_offlineLoggedCities.contains(cityId)) {
          print('📴 ОФФЛАЙН: Используем старый кеш (возраст: ${cached.age.inMinutes}м)');
          _offlineLoggedCities.add(cityId);
        }
        return cached.weather;
      } else {
        print('❌ ОФФЛАЙН + нет кеша');
        throw const SocketException('Нет интернета и кеша');
      }
    }

    try {
      print('🌐 Загружаем свежие данные с API...');

      final weatherModel = await remote.getWeatherByCoords(
        lat,
        lon,
        forceRefresh: forceRefresh,
      );

      // Просто передаём weatherModel напрямую — он уже является Weather
      // через наследование WeatherModel extends Weather
      await cache.saveWeather(cityId, weatherModel);

      _offlineLoggedCities.remove(cityId);
      print('✅ Данные обновлены с API и сохранены в кеш');
      return weatherModel;

    } catch (e) {
      print('❌ Ошибка API: $e');

      if (cached != null) {
        print('📦 Используем старый кеш из-за ошибки API (возраст: ${cached.age.inMinutes}м)');
        return cached.weather;
      }

      print('❌ Нет кеша, пробрасываем ошибку');
      rethrow;
    }
  }
}