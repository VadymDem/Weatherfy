import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/repositories/city_repository.dart';

class AddCityUseCase {
  final CityRepository repository;

  AddCityUseCase(this.repository);

  Future<void> call(City city) async {
    await repository.addCity(city);
  }
}