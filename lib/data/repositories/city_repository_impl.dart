import 'package:weatherfy/data/data_sources/local_city_storage.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/repositories/city_repository.dart';

class CityRepositoryImpl implements CityRepository {
  final LocalCityStorage storage;

  CityRepositoryImpl(this.storage);

  @override
  Future<List<City>> getCities() async {
    return await storage.getCities();
  }

  @override
  Future<void> addCity(City city) async {
    await storage.addCity(city);
  }

  @override
  Future<void> removeCityById(String id) async {
    await storage.removeCityById(id);
  }

  @override
  Future<void> setHomeCity(String id) async {
    await storage.setHomeCity(id);
  }
}