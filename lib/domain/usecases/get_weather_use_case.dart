import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/domain/repositories/weather_repository.dart';

class GetWeatherUseCase {
  final WeatherRepository repository;

  GetWeatherUseCase(this.repository);

  Future<Weather> call({
    required String cityId,
    required double lat,
    required double lon,
  }) async {
    return repository.getWeatherByCoords(
      cityId: cityId,
      lat: lat,
      lon: lon,
    );
  }
}
