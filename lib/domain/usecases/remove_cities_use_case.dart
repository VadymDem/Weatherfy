import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/repositories/city_repository.dart';

class RemoveCitiesUseCase {
  final CityRepository cityRepo;
  final DiskCacheManager cache;

  RemoveCitiesUseCase(this.cityRepo, this.cache);

  Future<void> call(List<City> cities) async {
    for (final city in cities) {
      await cityRepo.removeCityById(city.id);
      await cache.removeWeather(city.id);
    }
  }
}
