import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/data/data_sources/local_city_storage.dart';
import 'package:weatherfy/data/repositories/city_repository_impl.dart';
import 'package:weatherfy/domain/entities/city.dart';

// Основной провайдер списка городов
final cityListProvider = FutureProvider<List<City>>((ref) async {
  final storage = LocalCityStorageImpl();
  final repository = CityRepositoryImpl(storage);
  return await repository.getCities();
});