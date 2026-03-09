import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/domain/repositories/weather_repository.dart';

class CacheEntry {
  final Weather weather;
  final DateTime savedAt;

  CacheEntry(this.weather, this.savedAt);

  // ✅ ССЫЛКА на константу из DiskCacheManager
  bool get isExpired =>
      DateTime.now().difference(savedAt) > DiskCacheManager.cacheDuration;
}

class CachedWeatherRepository implements WeatherRepository {
  final WeatherRepository _remoteRepository;
  final DiskCacheManager _diskCache;
  final Map<String, CacheEntry> _memoryCache = {};

  // Время жизни кэша - 10 минут
  static const Duration cacheDuration = Duration(minutes: 10);

  CachedWeatherRepository(this._remoteRepository, this._diskCache);

  @override
  Future<Weather> getWeatherByCoords({
    required String cityId,
    required double lat,
    required double lon,
    bool forceRefresh = false,
  }) async {
    print('📦 CachedWeatherRepository: cityId=$cityId, forceRefresh=$forceRefresh');

    // Если принудительное обновление — пропускаем ВЕСЬ кэш
    if (forceRefresh) {
      print('🔄 Force refresh - загружаем с сервера');
      try {
        final weather = await _remoteRepository.getWeatherByCoords(
          cityId: cityId,
          lat: lat,
          lon: lon,
          forceRefresh: true,
        );
        // Обновляем кэш с актуальным временем
        _memoryCache[cityId] = CacheEntry(weather, weather.fetchedAt);
        await _diskCache.saveWeather(cityId, weather);
        print('✅ Данные обновлены и сохранены в кэш');
        return weather;
      } catch (e) {
        print('❌ Ошибка при force refresh: $e');
        // При ошибке — возвращаем старый кэш если есть
        final cached = await _getAnyCachedWeather(cityId);
        if (cached != null) {
          print('📦 Возвращаем старый кэш из-за ошибки');
          return cached;
        }
        rethrow;
      }
    }

    // === СТАНДАРТНАЯ ЛОГИКА (без forceRefresh) ===

    // 1️⃣ Проверяем memory cache
    final memoryEntry = _memoryCache[cityId];
    if (memoryEntry != null && !memoryEntry.isExpired) {
      print('💾 Данные из memory cache (свежие)');
      return memoryEntry.weather;
    }

    // Если memory cache устарел - удаляем его
    if (memoryEntry != null && memoryEntry.isExpired) {
      print('🗑️ Memory cache устарел - удаляем');
      _memoryCache.remove(cityId);
    }

    // 2️⃣ Проверяем disk cache
    final diskResult = await _diskCache.getCachedWeather(cityId);
    final diskWeather = diskResult?.weather;

    if (diskWeather != null) {
      final age = DateTime.now().difference(diskWeather.fetchedAt);
      print('💿 Disk cache найден, возраст: ${age.inMinutes} минут');

      if (age < cacheDuration) {
        print('✅ Disk cache свежий - используем');
        // Восстанавливаем в memory cache
        _memoryCache[cityId] = CacheEntry(diskWeather, diskWeather.fetchedAt);
        return diskWeather;
      } else {
        print('⚠️ Disk cache устарел (${age.inMinutes} минут)');
      }
    }

    // 3️⃣ Пытаемся загрузить свежие данные с сервера
    print('🌐 Загружаем свежие данные с сервера');
    try {
      final weather = await _remoteRepository.getWeatherByCoords(
        cityId: cityId,
        lat: lat,
        lon: lon,
        forceRefresh: false,
      );

      print('✅ Данные загружены с сервера');
      // Сохраняем в оба кэша
      _memoryCache[cityId] = CacheEntry(weather, weather.fetchedAt);
      await _diskCache.saveWeather(cityId, weather);
      return weather;
    } catch (e) {
      print('❌ Ошибка загрузки с сервера: $e');

      // 4️⃣ Оффлайн-режим - возвращаем устаревший кэш если есть
      if (diskWeather != null) {
        print('📦 Оффлайн: возвращаем устаревший disk cache');
        _memoryCache[cityId] = CacheEntry(diskWeather, diskWeather.fetchedAt);
        return diskWeather;
      }

      print('❌ Нет никакого кэша - пробрасываем ошибку');
      rethrow;
    }
  }

  // Вспомогательный метод для получения любого доступного кэша
  Future<Weather?> _getAnyCachedWeather(String cityId) async {
    // Сначала memory
    final memoryEntry = _memoryCache[cityId];
    if (memoryEntry != null) {
      return memoryEntry.weather;
    }

    // Потом disk
    final diskResult = await _diskCache.getCachedWeather(cityId);
    if (diskResult?.weather != null) {
      final weather = diskResult!.weather;
      _memoryCache[cityId] = CacheEntry(weather, weather.fetchedAt);
      return weather;
    }

    return null;
  }

  // Метод для очистки устаревшего memory cache (можно вызывать периодически)
  void cleanExpiredMemoryCache() {
    final expiredKeys = _memoryCache.entries
        .where((entry) => entry.value.isExpired)
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      _memoryCache.remove(key);
    }

    if (expiredKeys.isNotEmpty) {
      print('🗑️ Очищено устаревших записей из memory cache: ${expiredKeys.length}');
    }
  }
}