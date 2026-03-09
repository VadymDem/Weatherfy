import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherfy/domain/entities/city.dart';

abstract class LocalCityStorage {
  Future<List<City>> getCities();
  Future<void> addCity(City city);
  Future<void> removeCityById(String id);
}

class LocalCityStorageImpl implements LocalCityStorage {
  static const String _keyCities = 'cities';

  @override
  Future<List<City>> getCities() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyCities) ?? [];

    return jsonList.map((e) {
      final map = json.decode(e) as Map<String, dynamic>;
      return City(
        id: map['id'] as String,
        name: map['name'] as String,
        country: map['country'] as String,
        // ✅ Добавляем координаты
        lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
        lon: (map['lon'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();
  }

  @override
  Future<void> addCity(City city) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyCities) ?? [];

    jsonList.add(json.encode({
      'id': city.id,
      'name': city.name,
      'country': city.country,
      'lat': city.lat,
      'lon': city.lon,
    }));

    await prefs.setStringList(_keyCities, jsonList);
  }

  @override
  Future<void> removeCityById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyCities) ?? [];

    final updatedList = jsonList.where((e) {
      final map = json.decode(e) as Map<String, dynamic>;
      return map['id'] != id;
    }).toList();

    await prefs.setStringList(_keyCities, updatedList);
  }
}