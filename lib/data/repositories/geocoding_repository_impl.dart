import 'package:weatherfy/data/data_sources/remote_geocoding_datasource.dart';
import 'package:weatherfy/domain/entities/geocoding_result.dart';
import 'package:weatherfy/domain/repositories/geocoding_repository.dart';

class GeocodingRepositoryImpl implements GeocodingRepository {
  final RemoteGeocodingDataSource dataSource;

  GeocodingRepositoryImpl(this.dataSource);

  @override
  Future<List<GeocodingResult>> searchCitiesByName(String query) async {
    final models = await dataSource.searchCitiesByName(query);
    return models;
  }
}