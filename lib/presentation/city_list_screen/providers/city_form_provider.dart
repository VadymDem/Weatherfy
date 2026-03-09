import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/geocoding_result.dart';

class CityFormState {
  final GeocodingResult? selectedResult;
  final bool showResults;
  final String searchQuery;

  CityFormState({
    this.selectedResult,
    this.showResults = false,
    this.searchQuery = '',
  });

  CityFormState copyWith({
    GeocodingResult? selectedResult,
    bool? showResults,
    String? searchQuery,
  }) {
    return CityFormState(
      selectedResult: selectedResult ?? this.selectedResult,
      showResults: showResults ?? this.showResults,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class CityFormNotifier extends StateNotifier<CityFormState> {
  CityFormNotifier() : super(CityFormState());

  void updateSearchQuery(String query) {
    state = state.copyWith(
      searchQuery: query,
      showResults: query.length >= 3,
      selectedResult: null,
    );
  }

  void selectResult(GeocodingResult result) {
    state = state.copyWith(
      selectedResult: result,
      showResults: false,
    );
  }

  void clearForm() {
    state = CityFormState();
  }

  void hideResults() {
    state = state.copyWith(showResults: false);
  }
}

final cityFormProvider = StateNotifierProvider<CityFormNotifier, CityFormState>((ref) {
  return CityFormNotifier();
});