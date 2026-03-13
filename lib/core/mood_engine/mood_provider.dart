import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:weatherfy/core/constants/api_constants.dart';
import 'package:weatherfy/core/mood_engine/mood_model.dart';
import 'package:weatherfy/core/utils/climate_zone_resolver.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/weather_screen/providers/weather_provider.dart';

// Домашний город (переиспользуется в MusicScreen)
final homeCityProvider = Provider<City?>((ref) {
  final citiesAsync = ref.watch(cityListProvider);
  return citiesAsync.whenData((cities) {
    try {
      return cities.firstWhere((c) => c.isHome);
    } catch (_) {
      return cities.isNotEmpty ? cities.first : null;
    }
  }).value;
});

final moodProvider = FutureProvider<MoodModel?>((ref) async {
  final homeCity = ref.watch(homeCityProvider);
  if (homeCity == null) return null;

  final args = (cityId: homeCity.id, lat: homeCity.lat, lon: homeCity.lon);
  final weatherAsync = ref.watch(weatherNotifierProvider(args));

  final weather = weatherAsync.value;
  if (weather == null) return null;

  // climateZone вычисляется по широте — не нужно хранить в City
  final climateZone = getClimateZone(homeCity.lat);

  final uri = Uri.parse('${ApiConstants.backendBaseUrl}/mood');
  final response = await http.post(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'weather': {
        'temp': weather.temp,
        'feels_like': weather.feelsLike,
        'humidity': weather.humidity,
        'cloudiness': weather.cloudiness,
        'wind_speed': weather.windSpeed,
        'description': weather.description,
        'icon': weather.iconCode, // Weather использует iconCode
        'sunrise': weather.sunrise.toIso8601String(),
        'sunset': weather.sunset.toIso8601String(),
      },
      'latitude': homeCity.lat,
      'climate_zone': climateZone,
    }),
  );

  if (response.statusCode != 200) {
    throw Exception('Ошибка расчёта настроения: ${response.statusCode}');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;
  return MoodModel(
    energy: (json['energy'] as num).toDouble(),
    valence: (json['valence'] as num).toDouble(),
  );
});