import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';

// Провайдер для выбранного города (для автоскролла)
final selectedCityProvider = StateProvider<City?>((ref) => null);