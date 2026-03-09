import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/presentation/repository_providers.dart';

// Тип для параметров (Record)
typedef WeatherArgs = ({String cityId, double lat, double lon});

/// ✅ Поток тикает каждую минуту для проверки истечения кеша
/// Но реальное обновление происходит только когда кеш просрочен (> 10 минут)
final weatherSyncPulseProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});

final weatherNotifierProvider =
AsyncNotifierProvider.autoDispose.family<WeatherNotifier, Weather, WeatherArgs>(
      () => WeatherNotifier(),
);

class WeatherNotifier extends AutoDisposeFamilyAsyncNotifier<Weather, WeatherArgs> {
  int _errorCount = 0;
  bool _isOfflineMessageLogged = false;
  bool _isErrorMessageLogged = false;
  Timer? _retryTimer; // Быстрый retry при оффлайне

  @override
  FutureOr<Weather> build(WeatherArgs arg) {
    // Удерживаем состояние в памяти
    ref.keepAlive();

    // Отменяем таймер при dispose
    ref.onDispose(() {
      _retryTimer?.cancel();
    });

    // Слушаем глобальный пульс (тикает каждую минуту)
    ref.listen(weatherSyncPulseProvider, (previous, next) {
      _onSyncTick();
    });

    return _fetchWeather(forceRefresh: false);
  }

  /// Реакция на минутный тик пульса
  void _onSyncTick() async {
    if (state.isLoading || !state.hasValue) return;

    final weather = state.value!;
    final now = DateTime.now();
    final age = now.difference(weather.fetchedAt);

    // ✅ КЛЮЧЕВАЯ ЛОГИКА: Обновляем только когда кеш просрочен (> 10 минут)
    if (age > DiskCacheManager.cacheDuration) {
      print('⏰ [${arg.cityId}] Кеш просрочен (${age.inMinutes}м) - обновляем');

      // Если были ошибки, применяем экспоненциальный откат
      if (_errorCount > 0) {
        final retryMinutes = _errorCount <= 3 ? _errorCount : 15;
        if (age.inMinutes >= retryMinutes) {
          _performUpdate();
        } else {
          print('⏳ [${arg.cityId}] Ждем retry через ${retryMinutes - age.inMinutes}м');
        }
      } else {
        // Ошибок нет - обновляем сразу
        _performUpdate();
      }
    } else {
      // Кеш еще свежий
      final remaining = DiskCacheManager.cacheDuration - age;
      print('✅ [${arg.cityId}] Кеш свежий (осталось ${remaining.inMinutes}м)');
    }
  }

  /// Запускаем быстрый retry-таймер при оффлайне (каждые 15 секунд)
  void _startRetryTimer() {
    _retryTimer?.cancel();

    print('🔄 [${arg.cityId}] Запускаем retry-таймер (каждые 15 сек)');
    _retryTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!state.isLoading) {
        print('🔄 [${arg.cityId}] Retry попытка...');
        _performUpdate();
      }
    });
  }

  Future<void> _performUpdate() async {
    final oldState = state;
    state = await AsyncValue.guard(() => _fetchWeather(forceRefresh: false));

    // ✅ Если данные обновились (новый fetchedAt), форсируем rebuild
    if (oldState.hasValue && state.hasValue && _errorCount == 0) {
      final oldFetchedAt = oldState.value!.fetchedAt;
      final newFetchedAt = state.value!.fetchedAt;

      if (oldFetchedAt != newFetchedAt) {
        print('🔄 [${arg.cityId}] Данные обновлены! Старый: $oldFetchedAt, Новый: $newFetchedAt');

        // Форсируем rebuild через loading
        final tempState = state;
        state = const AsyncLoading();
        Future.microtask(() {
          state = tempState;
        });
      }
    }
  }

  Future<Weather> _fetchWeather({required bool forceRefresh}) async {
    final repository = ref.read(weatherRepositoryProvider);

    try {
      final weather = await repository.getWeatherByCoords(
        cityId: arg.cityId,
        lat: arg.lat,
        lon: arg.lon,
        forceRefresh: forceRefresh,
      );

      _logSuccess();

      // ✅ Останавливаем retry-таймер при успехе
      _retryTimer?.cancel();
      _retryTimer = null;

      _errorCount = 0;
      _isOfflineMessageLogged = false;
      _isErrorMessageLogged = false;

      return weather;
    } catch (error, stack) {
      _errorCount++;

      // ✅ Запускаем быстрый retry при оффлайне
      if (error is SocketException || error.toString().contains('Connectivity')) {
        if (_retryTimer == null || !_retryTimer!.isActive) {
          _startRetryTimer();
        }
      }

      // Если данные уже есть в стейте, возвращаем их (silent error mode)
      if (state.hasValue) {
        _logErrorSilently(error);
        return state.value!;
      }

      // Если данных нет (первый запуск), пробрасываем ошибку в UI
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// Публичный метод для ручного обновления (кнопка Refresh)
  Future<void> refresh() async {
    print('🔄 [${arg.cityId}] Ручное обновление');

    _isOfflineMessageLogged = false;
    _isErrorMessageLogged = false;
    _retryTimer?.cancel();

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchWeather(forceRefresh: true));
  }

  // --- Вспомогательные методы логирования ---

  void _logSuccess() {
    if (_isOfflineMessageLogged || _isErrorMessageLogged) {
      print('✅ [${arg.cityId}] Связь восстановлена. Данные актуальны.');
    }
  }

  void _logErrorSilently(Object error) {
    if (error is SocketException || error.toString().contains('Connectivity')) {
      if (!_isOfflineMessageLogged) {
        print('📴 [${arg.cityId}] Интернет недоступен. Работаем на кеше (Retry count: $_errorCount)');
        _isOfflineMessageLogged = true;
      }
    } else {
      if (!_isErrorMessageLogged) {
        print('⚠️ [${arg.cityId}] Ошибка сервера. Используем кеш. Ошибка: $error');
        _isErrorMessageLogged = true;
      }
    }
  }
}