import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weatherfy/core/constants/api_constants.dart';
import 'package:weatherfy/data/models/weather_model.dart';

abstract class RemoteWeatherDataSource {
  Future<WeatherModel> getWeatherByCoords(double lat, double lon,
      {bool forceRefresh = false});
}

class RemoteWeatherDataSourceImpl implements RemoteWeatherDataSource {
  @override
  Future<WeatherModel> getWeatherByCoords(
      double lat,
      double lon, {
        bool forceRefresh = false,
      }) async {
    final uri = Uri.parse('${ApiConstants.backendBaseUrl}/weather')
        .replace(queryParameters: {
      'lat': lat.toString(),
      'lon': lon.toString(),
    });

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final jsonMap = json.decode(response.body) as Map<String, dynamic>;
      return WeatherModel.fromBackendJson(jsonMap);
    } else {
      throw Exception('Ошибка загрузки погоды: ${response.statusCode}');
    }
  }
}