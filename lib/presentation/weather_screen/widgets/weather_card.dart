import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/utils/date_formatter.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'dart:io';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/weather_screen/providers/weather_provider.dart';
import 'package:weatherfy/presentation/time_ticker_provider.dart';
import 'package:weatherfy/presentation/weather_screen/widgets/weather_detail_modal.dart';

class WeatherCard extends ConsumerWidget {
  final City city;

  const WeatherCard({super.key, required this.city});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Используем новый weatherNotifierProvider
    final weatherAsync = ref.watch(
      weatherNotifierProvider((cityId: city.id, lat: city.lat, lon: city.lon)),
    );

    // ✅ Подписываемся на тикер времени для обновления текста "X мин назад"
    ref.watch(timeTickerProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(
          Icons.location_on,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(city.name),
        subtitle: Text(city.country),
        trailing: weatherAsync.when(
          data: (weather) {
            // ✅ Проверяем возраст кеша
            final age = DateTime.now().difference(weather.fetchedAt);
            final isExpired = age > DiskCacheManager.cacheDuration;

            // ✅ Цвет времени зависит от свежести кеша
            final timeColor = isExpired
                ? (isDark ? Colors.orange[300] : Colors.orange[700]) // Устаревший
                : (isDark ? Colors.grey[500] : Colors.grey[600]); // Свежий

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${weather.temp.toInt()}°',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ✅ Показываем иконку часов если кеш устарел
                    if (isExpired) ...[
                      Icon(
                        Icons.schedule,
                        size: 10,
                        color: timeColor,
                      ),
                      const SizedBox(width: 2),
                    ],
                    Text(
                      formatLastUpdate(weather.fetchedAt),
                      style: TextStyle(
                        fontSize: 10,
                        color: timeColor,
                        fontWeight: isExpired ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (err, stack) {
            // Обработка иконки оффлайна
            if (err is SocketException ||
                err.toString().contains('SocketException')) {
              return Icon(
                Icons.wifi_off,
                color: isDark ? Colors.grey[600] : Colors.grey,
              );
            }
            return const Icon(Icons.error_outline, color: Colors.red);
          },
        ),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => WeatherDetailModal(city: city),
          );
        },
      ),
    );
  }
}