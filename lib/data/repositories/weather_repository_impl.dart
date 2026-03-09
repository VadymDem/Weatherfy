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

  // Чтобы не спамить логи при оффлайне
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

    // 1️⃣ Получаем кеш (если есть)
    final cached = await cache.getCachedWeather(cityId);

    // 2️⃣ Если НЕ forceRefresh И кеш свежий (< 10 минут) — возвращаем сразу
    if (!forceRefresh && cached != null && cached.isFresh) {
      print('✅ Кеш свежий (возраст: ${cached.age.inMinutes}м) - возвращаем из кеша');
      return cached.weather;
    }

    // 3️⃣ Проверяем интернет
    final hasInternet = await _hasInternet;

    if (!hasInternet) {
      // ОФФЛАЙН режим
      if (cached != null) {
        // Возвращаем старый кеш, даже если он устарел
        if (!_offlineLoggedCities.contains(cityId)) {
          print('📴 ОФФЛАЙН: Используем старый кеш (возраст: ${cached.age.inMinutes}м)');
          _offlineLoggedCities.add(cityId);
        }
        return cached.weather;
      } else {
        // Нет ни интернета, ни кеша
        print('❌ ОФФЛАЙН + нет кеша');
        throw const SocketException('Нет интернета и кеша');
      }
    }

    // 4️⃣ Интернет ЕСТЬ — пробуем получить свежие данные
    try {
      print('🌐 Загружаем свежие данные с API...');

      final weatherModel = await remote.getWeatherByCoords(
        lat,
        lon,
        forceRefresh: forceRefresh,
      );

      // ✅ fetchedAt теперь всегда текущее время из WeatherModel.fromJson()
      final weather = Weather(
        temp: weatherModel.temp,
        description: weatherModel.description,
        iconCode: weatherModel.iconCode,
        feelsLike: weatherModel.feelsLike,
        windSpeed: weatherModel.windSpeed,
        humidity: weatherModel.humidity,
        pressure: weatherModel.pressure,
        visibility: weatherModel.visibility,
        cloudiness: weatherModel.cloudiness,
        precipitation: weatherModel.precipitation,
        sunrise: weatherModel.sunrise,
        sunset: weatherModel.sunset,
        fetchedAt: weatherModel.fetchedAt, // ✅ Уже текущее время
        rawTimezoneOffsetSeconds: weatherModel.rawTimezoneOffsetSeconds,
      );

      // ✅ КРИТИЧНО: Сохраняем новый кеш (старый перезапишется только здесь)
      await cache.saveWeather(cityId, weather);

      // Сбрасываем флаг оффлайн-логирования
      _offlineLoggedCities.remove(cityId);

      print('✅ Данные обновлены с API и сохранены в кеш');
      return weather;

    } catch (e) {
      // 5️⃣ ОШИБКА API — возвращаем старый кеш если есть
      print('❌ Ошибка API: $e');

      if (cached != null) {
        print('📦 Используем старый кеш из-за ошибки API (возраст: ${cached.age.inMinutes}м)');
        return cached.weather;
      }

      // Нет кеша вообще — пробрасываем ошибку
      print('❌ Нет кеша, пробрасываем ошибку');
      rethrow;
    }
  }
}