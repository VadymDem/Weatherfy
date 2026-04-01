import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:weatherfy/core/utils/input_validator.dart';
import 'package:weatherfy/data/data_sources/local_city_storage.dart';
import 'package:weatherfy/data/repositories/city_repository_impl.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/usecases/add_city_use_case.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_list_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_search_provider.dart';
import 'package:weatherfy/presentation/city_list_screen/providers/city_form_provider.dart';
import 'package:weatherfy/domain/entities/geocoding_result.dart';

class CityForm extends ConsumerStatefulWidget {
  const CityForm({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CityFormState();
}

class _CityFormState extends ConsumerState<CityForm> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode(); // ← Добавляем FocusNode
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose(); // ← Не забываем dispose
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (!InputValidator.isValidCityName(value)) {
      _controller.value = _controller.value.copyWith(
        text: _controller.text.substring(0, _controller.text.length - 1),
        selection: TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length - 1),
        ),
      );
      return;
    }

    String cityName = InputValidator.extractCityNameFromFormatted(value);

    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (cityName.length >= 3) {
        ref.read(cityFormProvider.notifier).updateSearchQuery(cityName);
        ref.refresh(citySearchProvider(cityName).future).ignore();
      } else {
        ref.read(cityFormProvider.notifier).hideResults();
      }
    });
  }

  void _onResultSelected(GeocodingResult result) {
    ref.read(cityFormProvider.notifier).selectResult(result);
    _controller.text = result.displayName;
    _focusNode.unfocus(); // ← Снимаем фокус
  }

  void _onAddPressed() async {
    final formState = ref.read(cityFormProvider);

    if (formState.selectedResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите город из списка')),
      );
      return;
    }

    final city = formState.selectedResult!.toCity();

    final storage = LocalCityStorageImpl();
    final repository = CityRepositoryImpl(storage);
    final useCase = AddCityUseCase(repository);

    try {
      await useCase(city);

      ref.invalidate(cityListProvider);

      ref.read(cityFormProvider.notifier).clearForm();
      _controller.clear();
      _focusNode.unfocus(); // ← Снимаем фокус

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${city.displayName} добавлен')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(cityFormProvider);
    final searchQuery = formState.searchQuery;
    final searchResults = searchQuery.length >= 3
        ? ref.watch(citySearchProvider(searchQuery))
        : const AsyncValue.data(<GeocodingResult>[]);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Название города',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            focusNode: _focusNode, // ← Подключаем FocusNode
            onChanged: _onTextChanged,
            // ← Добавляем onTapOutside для снятия фокуса
            onTapOutside: (event) {
              _focusNode.unfocus();
            },
            decoration: const InputDecoration(
              hintText: 'Введите название города...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),

          if (formState.showResults &&
              searchResults.maybeWhen(
                data: (data) => data.isNotEmpty,
                orElse: () => false,
              ))
            Container(
              height: 200,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: searchResults.when(
                data: (results) => ListView.separated(
                  shrinkWrap: true,
                  itemCount: results.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = results[i];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.location_city,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                      title: Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        item.state != null && item.state!.isNotEmpty
                            ? '${item.state}, ${item.country}'
                            : item.country,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      trailing: Text(
                        '${item.lat.toStringAsFixed(2)}, ${item.lon.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
                        ),
                      ),
                      onTap: () => _onResultSelected(item),
                    );
                  },
                ),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, st) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Ошибка поиска: ${err.toString()}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          if (formState.showResults &&
              searchResults.maybeWhen(
                data: (data) => data.isEmpty,
                orElse: () => false,
              ))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Город не найден. Попробуйте другой запрос.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: formState.selectedResult != null ? _onAddPressed : null,
              icon: const Icon(Icons.add_location),
              label: const Text('Добавить город'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}