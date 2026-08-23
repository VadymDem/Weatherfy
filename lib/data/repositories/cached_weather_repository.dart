import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/domain/repositories/weather_repository.dart';

class CacheEntry {
  final Weather weather;
  final DateTime savedAt;

  CacheEntry(this.weather, this.savedAt);

  bool get isExpired =>
      DateTime.now().difference(savedAt) > DiskCacheManager.cacheDuration;
}

class CachedWeatherRepository implements WeatherRepository {
  final WeatherRepository _remoteRepository;
  final DiskCacheManager _diskCache;
  final Map<String, CacheEntry> _memoryCache = {};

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

    if (forceRefresh) {
      print('🔄 Примусове оновлення - завантажуємо з сервера');
      try {
        final weather = await _remoteRepository.getWeatherByCoords(
          cityId: cityId,
          lat: lat,
          lon: lon,
          forceRefresh: true,
        );
        _memoryCache[cityId] = CacheEntry(weather, weather.fetchedAt);
        await _diskCache.saveWeather(cityId, weather);
        print('✅ Дані оновлені та збережені в кеш');
        return weather;
      } catch (e) {
        print('❌ Помилка під час примусового оновлення: $e');
        final cached = await _getAnyCachedWeather(cityId);
        if (cached != null) {
          print('📦 Повертаємо старий кеш через помилку');
          return cached;
        }
        rethrow;
      }
    }

    final memoryEntry = _memoryCache[cityId];
    if (memoryEntry != null && !memoryEntry.isExpired) {
      print('💾 Дані з memory cache (свіжі)');
      return memoryEntry.weather;
    }

    if (memoryEntry != null && memoryEntry.isExpired) {
      print('🗑️ Memory cache застарів - видаляємо');
      _memoryCache.remove(cityId);
    }

    final diskResult = await _diskCache.getCachedWeather(cityId);
    final diskWeather = diskResult?.weather;

    if (diskWeather != null) {
      final age = DateTime.now().difference(diskWeather.fetchedAt);
      print('💿 Disk cache знайдено, вік: ${age.inMinutes} хвилин');

      if (age < cacheDuration) {
        print('✅ Disk cache свіжий - використовуємо');
        _memoryCache[cityId] = CacheEntry(diskWeather, diskWeather.fetchedAt);
        return diskWeather;
      } else {
        print('⚠️ Disk cache застарів (${age.inMinutes} хвилин)');
      }
    }

    print('🌐 Завантажуємо свіжі дані з сервера');
    try {
      final weather = await _remoteRepository.getWeatherByCoords(
        cityId: cityId,
        lat: lat,
        lon: lon,
        forceRefresh: false,
      );

      print('✅ Дані завантажено з сервера');
      _memoryCache[cityId] = CacheEntry(weather, weather.fetchedAt);
      await _diskCache.saveWeather(cityId, weather);
      return weather;
    } catch (e) {
      print('❌ Помилка завантаження з сервера: $e');

      if (diskWeather != null) {
        print('📦 Офлайн: повертаємо застарілий disk cache');
        _memoryCache[cityId] = CacheEntry(diskWeather, diskWeather.fetchedAt);
        return diskWeather;
      }

      print('❌ Немає жодного кешу - передаємо помилку далі');
      rethrow;
    }
  }

  Future<Weather?> _getAnyCachedWeather(String cityId) async {
    final memoryEntry = _memoryCache[cityId];
    if (memoryEntry != null) {
      return memoryEntry.weather;
    }

    final diskResult = await _diskCache.getCachedWeather(cityId);
    if (diskResult?.weather != null) {
      final weather = diskResult!.weather;
      _memoryCache[cityId] = CacheEntry(weather, weather.fetchedAt);
      return weather;
    }

    return null;
  }

  void cleanExpiredMemoryCache() {
    final expiredKeys = _memoryCache.entries
        .where((entry) => entry.value.isExpired)
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      _memoryCache.remove(key);
    }

    if (expiredKeys.isNotEmpty) {
      print('🗑️ Очищено застарілих записів з memory cache: ${expiredKeys.length}');
    }
  }
}