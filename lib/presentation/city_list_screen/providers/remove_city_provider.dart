import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/data/data_sources/local_city_storage.dart';
import 'package:weatherfy/data/repositories/city_repository_impl.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/usecases/remove_cities_use_case.dart';
import 'package:weatherfy/presentation/cache_info_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';

final removeCitiesUseCaseProvider = Provider<RemoveCitiesUseCase>((ref) {
  final storage = LocalCityStorageImpl();
  final repository = CityRepositoryImpl(storage);
  final cacheManager = DiskCacheManager();
  return RemoveCitiesUseCase(repository, cacheManager);
});

final removeCityActionProvider =
Provider<Future<void> Function(City)>((ref) {
  return (city) async {
    final useCase = ref.read(removeCitiesUseCaseProvider);
    await useCase([city]);

    ref.invalidate(cityListProvider);
    ref.invalidate(cacheInfoProvider); // 🔥 вот это лечит «таймер тикает»
  };
});


// Провайдер для удаления нескольких городов
final removeCitiesActionProvider = Provider<Future<void> Function(List<City>)>((ref) {
  return (List<City> cities) async {
    final useCase = ref.read(removeCitiesUseCaseProvider);
    await useCase(cities);
    ref.invalidate(cityListProvider);
  };
});