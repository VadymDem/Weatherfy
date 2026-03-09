import 'package:weatherfy/domain/entities/geocoding_result.dart';
import 'package:weatherfy/domain/repositories/geocoding_repository.dart';

class SearchCitiesByNameUseCase {
  final GeocodingRepository repository;

  SearchCitiesByNameUseCase(this.repository);

  Future<List<GeocodingResult>> call(String query) async {
    return await repository.searchCitiesByName(query);
  }
}