import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';

// Провайдер для текущей страницы
final currentPageProvider = StateProvider<int>((ref) => 1);

// Тип коллбека для открытия модалки
typedef ShowWeatherModalCallback = void Function(City city);

// Провайдер для коллбека открытия модалки
final showWeatherModalCallbackProvider = StateProvider<ShowWeatherModalCallback?>((ref) => null);

// Провайдер для запроса навигации
class NavigationRequest {
  final City city;
  final int timestamp;

  NavigationRequest(this.city, this.timestamp);
}

final navigationRequestProvider = StateProvider<NavigationRequest?>((ref) => null);