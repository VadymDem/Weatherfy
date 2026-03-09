import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';

class CitySelectionNotifier extends StateNotifier<List<City>> {
  CitySelectionNotifier() : super([]);

  void toggleCity(City city) {
    if (state.any((c) => c.id == city.id)) {
      state = state.where((c) => c.id != city.id).toList();
    } else {
      state = [...state, city];
    }
  }

  void clearSelection() {
    state = [];
  }

  bool isSelected(City city) {
    return state.any((c) => c.id == city.id);
  }
}

final citySelectionProvider = StateNotifierProvider<CitySelectionNotifier, List<City>>((ref) {
  return CitySelectionNotifier();
});

final isSelectionModeProvider = StateProvider<bool>((ref) => false);