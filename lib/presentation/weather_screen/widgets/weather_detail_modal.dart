import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:weatherfy/core/utils/date_formatter.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart'; // ✅ Импортируем для TTL
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/presentation/weather_screen/providers/weather_provider.dart';
import 'package:weatherfy/presentation/time_ticker_provider.dart';

class WeatherDetailModal extends ConsumerWidget {
  final City city;

  const WeatherDetailModal({super.key, required this.city});

  String _formatCityTime(DateTime utc, int offsetSeconds) {
    final local = utc.add(Duration(seconds: offsetSeconds));
    return DateFormat('HH:mm').format(local);
  }

  String _formatUtcOffset(int offsetSeconds) {
    final hours = offsetSeconds ~/ 3600;
    final minutes = (offsetSeconds.abs() % 3600) ~/ 60;
    final sign = hours >= 0 ? '+' : '';

    return minutes == 0
        ? 'UTC$sign$hours'
        : 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  }

  String _formatSunTime(DateTime utc, int offsetSeconds) {
    return '${_formatCityTime(utc, offsetSeconds)}\n'
        '${_formatUtcOffset(offsetSeconds)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      weatherNotifierProvider((cityId: city.id, lat: city.lat, lon: city.lon)),
    );

    // ✅ Подписываемся на тикер времени для обновления "X мин назад"
    ref.watch(timeTickerProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = Theme.of(context).colorScheme.surface;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final secondaryTextColor = Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
    final cardColor = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : Colors.grey[100]!;

    return FractionallySizedBox(
      heightFactor: 5 / 6,
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: secondaryTextColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  city.name,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: textColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Text(
              city.country,
              style: TextStyle(fontSize: 16, color: secondaryTextColor),
            ),

            const SizedBox(height: 4),

            /// ✅ Last update с индикатором устаревшего кеша
            weatherAsync.when(
              data: (weather) {
                final age = DateTime.now().difference(weather.fetchedAt);
                final isExpired = age > DiskCacheManager.cacheDuration;

                // Цвет зависит от свежести кеша
                final updateColor = isExpired
                    ? (isDark ? Colors.orange[300] : Colors.orange[700])
                    : secondaryTextColor;

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isExpired) ...[
                      Icon(
                        Icons.schedule,
                        size: 12,
                        color: updateColor,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      'Обновлено: ${formatLastUpdate(weather.fetchedAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: updateColor,
                        fontWeight: isExpired ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                );
              },
              loading: () => Text(
                'Загрузка...',
                style: TextStyle(fontSize: 12, color: secondaryTextColor),
              ),
              error: (err, _) => Text(
                'Ошибка загрузки',
                style: TextStyle(fontSize: 12, color: secondaryTextColor),
              ),
            ),
            const SizedBox(height: 12),

            /// Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: weatherAsync.when(
                  data: (weather) => Column(
                    children: [
                      CachedNetworkImage(
                        imageUrl:
                        'https://openweathermap.org/img/wn/${weather.iconCode}@2x.png',
                        width: 80,
                        height: 80,
                        placeholder: (_, __) =>
                        const CircularProgressIndicator(),
                        errorWidget: (_, __, ___) =>
                        const Icon(Icons.cloud_off),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        '${weather.temp.toInt()}°',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      Text(
                        weather.description,
                        style: TextStyle(fontSize: 16, color: textColor),
                      ),
                      Text(
                        'Ощущается как ${weather.feelsLike.toInt()}°',
                        style: TextStyle(color: secondaryTextColor),
                      ),

                      const SizedBox(height: 24),
                      Divider(color: secondaryTextColor.withOpacity(0.2)),
                      const SizedBox(height: 16),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.95,
                        children: [
                          _WeatherDetailItem(
                            label: 'Ветер',
                            value: '${weather.windSpeed} м/с',
                            icon: Icons.air,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Влажность',
                            value: '${weather.humidity}%',
                            icon: Icons.water_drop,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Давление',
                            value: '${weather.pressure} мбар',
                            icon: Icons.compress,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Видимость',
                            value: '${(weather.visibility / 1000).toInt()} км',
                            icon: Icons.visibility,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Осадки',
                            value: weather.precipitation != null &&
                                weather.precipitation! > 0
                                ? '${weather.precipitation!.toStringAsFixed(1)} мм'
                                : 'Нет',
                            icon: Icons.grain,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Облачность',
                            value: '${weather.cloudiness}%',
                            icon: Icons.cloud,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Рассвет',
                            value: _formatSunTime(
                              weather.sunrise,
                              weather.rawTimezoneOffsetSeconds,
                            ),
                            icon: Icons.wb_sunny_outlined,
                            isMultiline: true,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                          _WeatherDetailItem(
                            label: 'Закат',
                            value: _formatSunTime(
                              weather.sunset,
                              weather.rawTimezoneOffsetSeconds,
                            ),
                            icon: Icons.wb_twilight,
                            isMultiline: true,
                            cardColor: cardColor,
                            textColor: textColor,
                            iconColor: secondaryTextColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () =>
                  const Center(child: CircularProgressIndicator()),
                  error: (err, _) {
                    if (err is SocketException ||
                        err.toString().contains('SocketException')) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off,
                              size: 48, color: secondaryTextColor),
                          const SizedBox(height: 8),
                          Text('Нет интернета',
                              style: TextStyle(color: textColor)),
                        ],
                      );
                    }
                    return Center(
                      child: Icon(Icons.error,
                          color: Theme.of(context).colorScheme.error),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherDetailItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isMultiline;
  final Color cardColor;
  final Color textColor;
  final Color iconColor;

  const _WeatherDetailItem({
    required this.label,
    required this.value,
    required this.icon,
    this.isMultiline = false,
    required this.cardColor,
    required this.textColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: iconColor),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isMultiline ? 11 : 14,
              height: isMultiline ? 1.3 : 1.0,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}