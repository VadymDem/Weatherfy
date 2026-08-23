import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';

final currentPageProvider = StateProvider<int>((ref) => 1);

typedef ShowWeatherModalCallback = void Function(City city);

final showWeatherModalCallbackProvider = StateProvider<ShowWeatherModalCallback?>((ref) => null);

class NavigationRequest {
  final City city;
  final int timestamp;

  NavigationRequest(this.city, this.timestamp);
}

final navigationRequestProvider = StateProvider<NavigationRequest?>((ref) => null);