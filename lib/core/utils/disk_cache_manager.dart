import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherfy/domain/entities/weather.dart';

class DiskCacheManager {
  static const String _cachePrefix = 'weather_cache_';

  // ✅ ЕДИНЫЙ TTL = 10 минут для всей системы
  static const Duration cacheDuration = Duration(minutes: 10);

  String _key(String cityId) => '$_cachePrefix$cityId';

  /// Получение погоды + информация об актуальности
  /// ВАЖНО: НИКОГДА не удаляет данные автоматически!
  Future<CachedWeatherResult?> getCachedWeather(String cityId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(cityId));
    if (raw == null) return null;

    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      final timestamp = DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int);
      final weather = Weather.fromJson(map['weather'] as Map<String, dynamic>);

      final age = DateTime.now().difference(timestamp);
      final isFresh = age <= cacheDuration;

      return CachedWeatherResult(
        weather: weather,
        isFresh: isFresh,
        savedAt: timestamp,
        age: age,
      );
    } catch (e) {
      print('⚠️ Ошибка чтения кеша для $cityId: $e');
      // В случае повреждения данных — очищаем запись
      await removeWeather(cityId);
      return null;
    }
  }

  /// Сохранение погоды
  /// ВАЖНО: Перезаписывает старый кеш только при успешном сохранении нового
  Future<void> saveWeather(String cityId, Weather weather) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      await prefs.setString(
        _key(cityId),
        json.encode({
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'weather': weather.toJson(),
        }),
      );
      print('💾 Кеш сохранен для $cityId');
    } catch (e) {
      print('❌ Ошибка сохранения кеша для $cityId: $e');
      // Если не удалось сохранить, старый кеш остается нетронутым
    }
  }

  /// Удаление кеша конкретного города (только по явному запросу)
  Future<void> removeWeather(String cityId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(cityId));
    print('🗑️ Кеш удален для $cityId');
  }

  /// Информация по одному кешу (для debug)
  Future<CacheInfo?> getCacheInfo(String cityId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(cityId));
    if (raw == null) return null;

    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      final savedAt = DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int);
      final age = DateTime.now().difference(savedAt);
      final remaining = cacheDuration - age;

      return CacheInfo(
        key: cityId,
        savedAt: savedAt,
        age: age,
        remainingTime: remaining > Duration.zero ? remaining : Duration.zero,
        isExpired: age > cacheDuration,
      );
    } catch (e) {
      return null;
    }
  }

  /// Вся информация по кешу (debug-экран)
  Future<List<CacheInfo>> getAllCacheInfo() async {
    final prefs = await SharedPreferences.getInstance();

    final keys = prefs.getKeys()
        .where((k) => k.startsWith(_cachePrefix))
        .map((k) => k.replaceFirst(_cachePrefix, ''))
        .toList();

    final List<CacheInfo> infos = [];

    for (final key in keys) {
      final info = await getCacheInfo(key);
      if (info != null) infos.add(info);
    }

    return infos;
  }

  /// Полная очистка кеша (для Settings)
  Future<void> clearAllCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_cachePrefix));

    for (final key in keys) {
      await prefs.remove(key);
    }

    print('🗑️ Весь кеш очищен');
  }

  /// Проверяет, свеж ли кэш (без загрузки данных)
  Future<bool> isWeatherFresh(String cityId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(cityId));
    if (raw == null) return false;

    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      final timestamp = DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int);
      final age = DateTime.now().difference(timestamp);
      return age <= cacheDuration;
    } catch (e) {
      return false;
    }
  }
}

class CacheInfo {
  final String key;
  final DateTime savedAt;
  final Duration age;
  final Duration remainingTime;
  final bool isExpired;

  CacheInfo({
    required this.key,
    required this.savedAt,
    required this.age,
    required this.remainingTime,
    required this.isExpired,
  });

  String get ageFormatted {
    final minutes = age.inMinutes;
    final seconds = age.inSeconds % 60;
    return '${minutes}м ${seconds}с';
  }

  String get remainingTimeFormatted {
    final minutes = remainingTime.inMinutes;
    final seconds = remainingTime.inSeconds % 60;
    return '${minutes}м ${seconds}с';
  }
}

class CachedWeatherResult {
  final Weather weather;
  final bool isFresh;
  final DateTime savedAt;
  final Duration age;

  const CachedWeatherResult({
    required this.weather,
    required this.isFresh,
    required this.savedAt,
    required this.age,
  });

  /// Возвращает true если кеш устарел (> 10 минут)
  bool get isExpired => !isFresh;

  /// Возвращает оставшееся время до истечения
  Duration get remainingTime {
    final remaining = DiskCacheManager.cacheDuration - age;
    return remaining > Duration.zero ? remaining : Duration.zero;
  }
}