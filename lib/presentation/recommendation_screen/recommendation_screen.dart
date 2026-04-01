import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/recommendation_engine/providers/recommendation_provider.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/city_recommendation_card.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/empty_state.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/error_state.dart';
import 'package:weatherfy/presentation/widgets/screen_header.dart';

class RecommendationScreen extends ConsumerWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citiesAsync = ref.watch(cityListProvider);

    return Scaffold(
      body: citiesAsync.when(
        data: (cities) {
          if (cities.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ScreenHeader(title: 'Рекомендации'),
                const Expanded(child: EmptyState()),
              ],
            );
          }

          final sorted = [...cities]..sort((a, b) {
            if (a.isHome) return -1;
            if (b.isHome) return 1;
            return 0;
          });

          // Разворачиваем автоматически если городов меньше трёх
          final autoExpand = sorted.length < 3;

          return RefreshIndicator(
            onRefresh: () => _refreshRecommendations(ref, sorted),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ScreenHeader(title: 'Рекомендации'),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final city = sorted[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (city.isHome)
                              Padding(
                                padding:
                                const EdgeInsets.fromLTRB(16, 16, 16, 8),
                                child: Row(
                                  children: [
                                    Icon(Icons.home,
                                        size: 14,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Основной город',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            CityRecommendationCard(
                              city: city,
                              initiallyExpanded: autoExpand,
                              key: ValueKey(city.id),
                            ),
                            if (city.isHome && sorted.length > 1)
                              const Divider(
                                  indent: 16, endIndent: 16, height: 24),
                          ],
                        );
                      },
                      childCount: sorted.length,
                    ),
                  ),
                ),
              ],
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

  Future<void> _refreshRecommendations(
      WidgetRef ref, List<City> cities) async {
    // Инвалидируем провайдеры для триггера обновления
    for (final city in cities) {
      ref.invalidate(cityRecommendationsProvider(city));
      ref.invalidate(recommendationContextProvider(city));
    }

    // Ждём завершения только для первого города (для отзывчивости UI)
    if (cities.isNotEmpty) {
      await ref.refresh(cityRecommendationsProvider(cities.first).future);
    }
  }
}