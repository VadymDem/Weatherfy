import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/data/data_sources/local_city_storage.dart';
import 'package:weatherfy/data/repositories/city_repository_impl.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_selection_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/widgets/city_form.dart';
import 'package:weatherfy/presentation/city_list_screen/widgets/city_list_widget.dart';

class CityListScreen extends ConsumerWidget {
  const CityListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citiesAsync = ref.watch(cityListProvider);
    final selectedCities = ref.watch(citySelectionProvider);
    final isSelectionMode = ref.watch(isSelectionModeProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weatherfy',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Добавьте город для отслеживания погоды',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 32),

              /// 🔹 Панель множественного выбора
              if (isSelectionMode && selectedCities.isNotEmpty)
                _SelectionBar(
                  count: selectedCities.length,
                  onDelete: () async {
                    await _removeSelectedCities(ref, selectedCities);
                  },
                  onCancel: () {
                    ref.read(citySelectionProvider.notifier).clearSelection();
                    ref.read(isSelectionModeProvider.notifier).state = false;
                  },
                ),

              const SizedBox(height: 16),

              const CityForm(),
              const SizedBox(height: 24),

              Expanded(
                child: citiesAsync.when(
                  data: (cities) => CityListWidget(cities: cities),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Ошибка: $err')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _removeSelectedCities(
      WidgetRef ref,
      List<City> selected,
      ) async {
    final storage = LocalCityStorageImpl();
    final repository = CityRepositoryImpl(storage);

    for (final city in selected) {
      await repository.removeCityById(city.id);
    }

    ref.read(citySelectionProvider.notifier).clearSelection();
    ref.read(isSelectionModeProvider.notifier).state = false;

    ref.invalidate(cityListProvider);
  }
}

/// 🔹 Верхняя панель выбора
class _SelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  const _SelectionBar({
    required this.count,
    required this.onCancel,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            '$count выбрано',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: onDelete,
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}