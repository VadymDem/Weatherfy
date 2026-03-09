import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static const String openWeatherMapBaseUrl = 'http://api.openweathermap.org/geo/1.0';
  static const String openWeatherMapWeatherUrl = 'https://api.openweathermap.org/data/2.5';
  static String get openWeatherMapApiKey => dotenv.env['OPENWEATHER_API_KEY'] ?? '';
}
