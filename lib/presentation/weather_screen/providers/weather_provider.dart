import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/presentation/repository_providers.dart';

typedef WeatherArgs = ({String cityId, double lat, double lon});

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
  Timer? _retryTimer;

  @override
  FutureOr<Weather> build(WeatherArgs arg) {
    ref.keepAlive();

    ref.onDispose(() {
      _retryTimer?.cancel();
    });

    ref.listen(weatherSyncPulseProvider, (previous, next) {
      _onSyncTick();
    });

    return _fetchWeather(forceRefresh: false);
  }

  void _onSyncTick() async {
    if (state.isLoading || !state.hasValue) return;

    final weather = state.value!;
    final now = DateTime.now();
    final age = now.difference(weather.fetchedAt);

    if (age > DiskCacheManager.cacheDuration) {
      print('⏰ [${arg.cityId}] Кеш прострочено (${age.inMinutes}хв) - оновлюємо');

      if (_errorCount > 0) {
        final retryMinutes = _errorCount <= 3 ? _errorCount : 15;
        if (age.inMinutes >= retryMinutes) {
          _performUpdate();
        } else {
          print('⏳ [${arg.cityId}] Чекаємо retry через ${retryMinutes - age.inMinutes}хв');
        }
      } else {
        _performUpdate();
      }
    } else {
      final remaining = DiskCacheManager.cacheDuration - age;
      print('✅ [${arg.cityId}] Кеш свіжий (залишилось ${remaining.inMinutes}хв)');
    }
  }

  void _startRetryTimer() {
    _retryTimer?.cancel();

    print('🔄 [${arg.cityId}] Запускаємо retry-таймер (кожні 15 сек)');
    _retryTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!state.isLoading) {
        print('🔄 [${arg.cityId}] Retry спроба...');
        _performUpdate();
      }
    });
  }

  Future<void> _performUpdate() async {
    final oldState = state;
    state = await AsyncValue.guard(() => _fetchWeather(forceRefresh: false));

    if (oldState.hasValue && state.hasValue && _errorCount == 0) {
      final oldFetchedAt = oldState.value!.fetchedAt;
      final newFetchedAt = state.value!.fetchedAt;

      if (oldFetchedAt != newFetchedAt) {
        print('🔄 [${arg.cityId}] Дані оновлено! Старий: $oldFetchedAt, Новий: $newFetchedAt');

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

      _retryTimer?.cancel();
      _retryTimer = null;

      _errorCount = 0;
      _isOfflineMessageLogged = false;
      _isErrorMessageLogged = false;

      return weather;
    } catch (error, stack) {
      _errorCount++;

      if (error is SocketException || error.toString().contains('Connectivity')) {
        if (_retryTimer == null || !_retryTimer!.isActive) {
          _startRetryTimer();
        }
      }

      if (state.hasValue) {
        _logErrorSilently(error);
        return state.value!;
      }

      Error.throwWithStackTrace(error, stack);
    }
  }

  Future<void> refresh() async {
    print('🔄 [${arg.cityId}] Ручне оновлення');

    _isOfflineMessageLogged = false;
    _isErrorMessageLogged = false;
    _retryTimer?.cancel();

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchWeather(forceRefresh: true));
  }

  void _logSuccess() {
    if (_isOfflineMessageLogged || _isErrorMessageLogged) {
      print('✅ [${arg.cityId}] Зв\'язок відновлено. Дані актуальні.');
    }
  }

  void _logErrorSilently(Object error) {
    if (error is SocketException || error.toString().contains('Connectivity')) {
      if (!_isOfflineMessageLogged) {
        print('📴 [${arg.cityId}] Інтернет недоступний. Працюємо на кеші (Retry count: $_errorCount)');
        _isOfflineMessageLogged = true;
      }
    } else {
      if (!_isErrorMessageLogged) {
        print('⚠️ [${arg.cityId}] Помилка сервера. Використовуємо кеш. Помилка: $error');
        _isErrorMessageLogged = true;
      }
    }
  }
}