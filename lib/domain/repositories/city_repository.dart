// domain/repositories/city_repository.dart
import 'package:weatherfy/domain/entities/city.dart';

abstract class CityRepository {
  Future<List<City>> getCities();
  Future<void> addCity(City city);
  Future<void> removeCityById(String id);
}