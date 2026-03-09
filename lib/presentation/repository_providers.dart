import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/data/data_sources/local_city_storage.dart';
import 'package:weatherfy/data/data_sources/remote_geocoding_datasource.dart';
import 'package:weatherfy/data/data_sources/remote_weather_datasource.dart';
import 'package:weatherfy/data/repositories/city_repository_impl.dart';
import 'package:weatherfy/data/repositories/geocoding_repository_impl.dart';
import 'package:weatherfy/data/repositories/weather_repository_impl.dart';
import 'package:weatherfy/domain/repositories/city_repository.dart';
import 'package:weatherfy/domain/repositories/geocoding_repository.dart';
import 'package:weatherfy/domain/repositories/weather_repository.dart';

final cityRepositoryProvider = Provider<CityRepository>((ref) {
  final storage = LocalCityStorageImpl();
  return CityRepositoryImpl(storage);
});

final geocodingRepositoryProvider = Provider<GeocodingRepository>((ref) {
  final dataSource = RemoteGeocodingDataSourceImpl();
  return GeocodingRepositoryImpl(dataSource);
});

final remoteWeatherDataSourceProvider = Provider<RemoteWeatherDataSource>((ref) {
  return RemoteWeatherDataSourceImpl();
});

final diskCacheManagerProvider = Provider<DiskCacheManager>((ref) {
  return DiskCacheManager();
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final dataSource = ref.read(remoteWeatherDataSourceProvider);
  final cache = ref.read(diskCacheManagerProvider); // ← добавили
  return WeatherRepositoryImpl(dataSource, cache); // ← передаём оба
});

