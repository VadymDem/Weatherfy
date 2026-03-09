import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/recommendation_engine/providers/recommendation_provider.dart';
import 'package:weatherfy/core/recommendation_engine/models/recommendation.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/recommendation_list.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/loading_state.dart';
import 'package:weatherfy/presentation/recommendation_screen/widgets/states/error_state.dart';

class CityRecommendationCard extends ConsumerStatefulWidget {
  final City city;

  const CityRecommendationCard({
    required this.city,
    super.key,
  });

  @override
  ConsumerState<CityRecommendationCard> createState() => _CityRecommendationCardState();
}

class _CityRecommendationCardState extends ConsumerState<CityRecommendationCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _animation;
  Recommendation? _previewRecommendation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  List<Recommendation> _reorderRecommendations(List<Recommendation> recommendations) {
    if (_previewRecommendation == null || recommendations.isEmpty) {
      return recommendations;
    }

    // Находим индекс превью-рекомендации
    final index = recommendations.indexWhere((rec) => rec == _previewRecommendation);

    if (index == -1 || index == 0) {
      return recommendations;
    }

    // Перемещаем превью-рекомендацию на первое место
    final reordered = List<Recommendation>.from(recommendations);
    final preview = reordered.removeAt(index);
    reordered.insert(0, preview);

    return reordered;
  }

  @override
  Widget build(BuildContext context) {
    final recommendationsAsync = ref.watch(cityRecommendationsProvider(widget.city));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Кликабельный заголовок города
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${widget.city.name}, ${widget.city.country}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Иконка сворачивания/разворачивания
                  RotationTransition(
                    turns: Tween<double>(begin: 0.0, end: 0.5).animate(_animation),
                    child: Icon(
                      Icons.expand_more,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Превью случайной рекомендации в свёрнутом состоянии
          if (!_isExpanded)
            recommendationsAsync.when(
              data: (recommendations) {
                if (recommendations.isEmpty) {
                  return const SizedBox.shrink();
                }
                // Выбираем случайную рекомендацию только если еще не выбрана
                if (_previewRecommendation == null ||
                    !recommendations.contains(_previewRecommendation)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _previewRecommendation = recommendations[Random().nextInt(recommendations.length)];
                      });
                    }
                  });
                }

                if (_previewRecommendation == null) {
                  return const SizedBox.shrink();
                }

                return _CollapsedPreview(recommendation: _previewRecommendation!);
              },
              loading: () => const SizedBox.shrink(),
              error: (err, stack) => const SizedBox.shrink(),
            ),

          // Анимированный список рекомендаций
          SizeTransition(
            sizeFactor: _animation,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: recommendationsAsync.when(
                data: (recommendations) => RecommendationList(
                  recommendations: _reorderRecommendations(recommendations),
                ),
                loading: () => const LoadingState(),
                error: (err, stack) => ErrorState(
                  error: 'Не удалось загрузить рекомендации',
                  onRetry: () => ref.invalidate(cityRecommendationsProvider(widget.city)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Виджет для превью рекомендации в свёрнутом состоянии
class _CollapsedPreview extends StatelessWidget {
  final Recommendation recommendation;

  const _CollapsedPreview({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: recommendation.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: recommendation.color,
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            recommendation.icon,
            size: 20,
            color: recommendation.color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              recommendation.title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: Colors.grey[400],
          ),
        ],
      ),
    );
  }
}