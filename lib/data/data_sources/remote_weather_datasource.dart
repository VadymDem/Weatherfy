import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weatherfy/core/constants/api_constants.dart';
import 'package:weatherfy/data/models/weather_model.dart';

abstract class RemoteWeatherDataSource {
  Future<WeatherModel> getWeatherByCoords(double lat, double lon, {bool forceRefresh = false}); // ← добавили параметр
}

class RemoteWeatherDataSourceImpl implements RemoteWeatherDataSource {
  @override
  Future<WeatherModel> getWeatherByCoords(
      double lat,
      double lon,
      {bool forceRefresh = false} // ← добавили параметр
      ) async {
    if (forceRefresh) {
      print('🌐 FORCE REFRESH: Запрос к API для $lat, $lon');
    }

    final url = Uri.parse('${ApiConstants.openWeatherMapWeatherUrl}/weather')
        .replace(queryParameters: {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'appid': ApiConstants.openWeatherMapApiKey,
      'units': 'metric',
      'lang': 'ru',
    });

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonMap = json.decode(response.body) as Map<String, dynamic>;
      return WeatherModel.fromJson(jsonMap);
    } else {
      throw Exception('Ошибка загрузки погоды: ${response.statusCode}');
    }
  }
}