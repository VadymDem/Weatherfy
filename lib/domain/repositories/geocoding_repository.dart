import 'package:weatherfy/domain/entities/geocoding_result.dart';

abstract class GeocodingRepository {
  Future<List<GeocodingResult>> searchCitiesByName(String query);
}// TODO Implement this library.