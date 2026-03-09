import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/recommendation_engine/providers/recommendation_provider.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/city_recommendation_card.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/empty_state.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/error_state.dart';

class RecommendationScreen extends ConsumerWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citiesAsync = ref.watch(cityListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Рекомендации'),
        elevation: 0,
      ),
      body: citiesAsync.when(
        data: (cities) {
          if (cities.isEmpty) {
            return const EmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => _refreshRecommendations(ref, cities),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: cities.length,
              itemBuilder: (context, index) => CityRecommendationCard(
                city: cities[index],
                key: ValueKey(cities[index].id),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => ErrorState(
          error: err.toString(),
          onRetry: () => ref.invalidate(cityListProvider),
        ),
      ),
    );
  }

  Future<void> _refreshRecommendations(WidgetRef ref, List<City> cities) async {
    for (final city in cities) {
      ref.invalidate(cityRecommendationsProvider(city));
      ref.invalidate(recommendationContextProvider(city));
    }

    if (cities.isNotEmpty) {
      await ref.refresh(cityRecommendationsProvider(cities.first).future);
    }
  }
}