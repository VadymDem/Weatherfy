import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';

final selectedCityProvider = StateProvider<City?>((ref) => null);