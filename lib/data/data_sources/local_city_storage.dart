import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherfy/domain/entities/city.dart';

abstract class LocalCityStorage {
  Future<List<City>> getCities();
  Future<void> addCity(City city);
  Future<void> removeCityById(String id);
  Future<void> setHomeCity(String id);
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
        state: map['state'] as String?,
        lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
        lon: (map['lon'] as num?)?.toDouble() ?? 0.0,
        isHome: map['isHome'] as bool? ?? false,
      );
    }).toList();
  }

  @override
  Future<void> addCity(City city) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyCities) ?? [];

    // Первый город или если нет ни одного домашнего — ставим isHome: true
    final hasHomeCity = jsonList.any((e) {
      final map = json.decode(e) as Map<String, dynamic>;
      return map['isHome'] == true;
    });
    final shouldBeHome = jsonList.isEmpty || !hasHomeCity;

    jsonList.add(json.encode({
      'id': city.id,
      'name': city.name,
      'country': city.country,
      if (city.state != null) 'state': city.state,
      'lat': city.lat,
      'lon': city.lon,
      'isHome': shouldBeHome,
    }));

    await prefs.setStringList(_keyCities, jsonList);
  }

  @override
  Future<void> removeCityById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyCities) ?? [];

    final removedWasHome = jsonList.any((e) {
      final map = json.decode(e) as Map<String, dynamic>;
      return map['id'] == id && map['isHome'] == true;
    });

    final updatedList = jsonList.where((e) {
      final map = json.decode(e) as Map<String, dynamic>;
      return map['id'] != id;
    }).toList();

    // Если удалили домашний — назначаем первый оставшийся
    if (removedWasHome && updatedList.isNotEmpty) {
      final firstMap = json.decode(updatedList.first) as Map<String, dynamic>;
      firstMap['isHome'] = true;
      updatedList[0] = json.encode(firstMap);
    }

    await prefs.setStringList(_keyCities, updatedList);
  }

  @override
  Future<void> setHomeCity(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_keyCities) ?? [];

    final updatedList = jsonList.map((e) {
      final map = json.decode(e) as Map<String, dynamic>;
      map['isHome'] = map['id'] == id;
      return json.encode(map);
    }).toList();

    await prefs.setStringList(_keyCities, updatedList);
  }
}