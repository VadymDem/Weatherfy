import 'package:weatherfy/domain/entities/weather.dart';

abstract class WeatherRepository {
  Future<Weather> getWeatherByCoords({
    required String cityId,
    required double lat,
    required double lon,
    bool forceRefresh = false,
  });
}