import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/geocoding_result.dart';
import 'package:weatherfy/presentation/repository_providers.dart';
import 'package:weatherfy/domain/usecases/search_cities_by_name_use_case.dart';

final citySearchProvider = FutureProvider.autoDispose.family<List<GeocodingResult>, String>((ref, query) async {
  final repository = ref.read(geocodingRepositoryProvider);
  final useCase = SearchCitiesByNameUseCase(repository);

  final results = await useCase(query);

  return results;
});