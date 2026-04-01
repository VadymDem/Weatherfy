import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/app_shell_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_selection_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/remove_city_provider.dart';

class CityListWidget extends ConsumerWidget {
  final List<City> cities;

  const CityListWidget({super.key, required this.cities});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelectionMode = ref.watch(isSelectionModeProvider);
    final removeCity = ref.read(removeCityActionProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (cities.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('Нет городов', style: TextStyle(fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: cities.length,
      itemBuilder: (context, index) {
        final city = cities[index];
        final isSelected =
        ref.watch(citySelectionProvider.notifier).isSelected(city);

        // ── Явный цвет карточки — берём из темы, не из cardTheme ──────────
        final defaultCardColor = Theme.of(context).colorScheme.surface;
        final selectedCardColor = isDark
            ? Colors.blue[900]?.withOpacity(0.3)
            : Colors.blue[100];

        return Dismissible(
          key: Key(city.id),
          direction: isSelectionMode
              ? DismissDirection.none
              : DismissDirection.horizontal,
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.endToStart) {
              _navigateToWeather(ref, city);
              return false;
            } else {
              return await _showDeleteConfirmation(context, city);
            }
          },
          onDismissed: (direction) {
            if (direction == DismissDirection.startToEnd) {
              removeCity(city);
            }
          },
          background: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white, size: 32),
          ),
          secondaryBackground: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud, color: Colors.white, size: 32),
                SizedBox(height: 4),
                Text(
                  'Погода',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          child: Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: isSelected ? 4 : 1,
            color: isSelected ? selectedCardColor : defaultCardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              )
                  : BorderSide.none,
            ),
            child: ListTile(
              leading: isSelectionMode
                  ? Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                color: isSelected ? Colors.blue : Colors.grey,
              )
                  : Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.location_on),
                  if (city.isHome)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.home,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      city.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (city.isHome) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.home,
                            size: 11,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Основной',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Text(city.country),
              onTap: isSelectionMode
                  ? () => ref
                  .read(citySelectionProvider.notifier)
                  .toggleCity(city)
                  : () => _navigateToWeather(ref, city),
              onLongPress: () {
                if (!isSelectionMode) {
                  ref.read(isSelectionModeProvider.notifier).state = true;
                }
                ref.read(citySelectionProvider.notifier).toggleCity(city);
              },
            ),
          ),
        );
      },
    );
  }

  void _navigateToWeather(WidgetRef ref, City city) {
    ref.read(navigationRequestProvider.notifier).state =
        NavigationRequest(city, DateTime.now().millisecondsSinceEpoch);
  }

  Future<bool> _showDeleteConfirmation(
      BuildContext context, City city) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Удалить город?'),
          ],
        ),
        content: Text(
          'Вы уверены, что хотите удалить ${city.name} из списка?'
              '${city.isHome ? '\n\nОсновной город будет автоматически назначен следующему в списке.' : ''}',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Отмена',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Удалить',
                style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    ) ??
        false;
  }
}