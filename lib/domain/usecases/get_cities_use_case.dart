import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/repositories/city_repository.dart';

class GetCitiesUseCase {
  final CityRepository repository;

  GetCitiesUseCase(this.repository);

  Future<List<City>> call() async {
    return await repository.getCities();
  }
}