import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:weatherfy/core/temp_unit_provider.dart';
import 'package:weatherfy/core/utils/date_formatter.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/entities/weather.dart';
import 'package:weatherfy/presentation/weather_screen/providers/weather_provider.dart';
import 'package:weatherfy/presentation/time_ticker_provider.dart';
import 'package:weatherfy/presentation/weather_screen/widgets/weather_detail_modal.dart';

class WeatherCard extends ConsumerWidget {
  final City city;

  const WeatherCard({super.key, required this.city});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      weatherNotifierProvider((cityId: city.id, lat: city.lat, lon: city.lon)),
    );
    ref.watch(timeTickerProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final tempUnit = ref.watch(tempUnitProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => WeatherDetailModal(city: city),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Верхняя строка: иконка + город + температура ──────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  weatherAsync.when(
                    data: (w) => Icon(w.icon, size: 36, color: primary),
                    loading: () => const SizedBox(width: 36, height: 36),
                    error: (_, __) => Icon(Icons.cloud_off,
                        size: 36,
                        color: isDark ? Colors.grey[600] : Colors.grey),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(city.name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        Text(city.country,
                            style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600])),
                      ],
                    ),
                  ),
                  weatherAsync.when(
                    data: (w) => _TempColumn(weather: w, isDark: isDark, tempUnit: tempUnit),
                    loading: () => const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (err, _) {
                      if (err is SocketException ||
                          err.toString().contains('SocketException')) {
                        return Icon(Icons.wifi_off,
                            color: isDark ? Colors.grey[600] : Colors.grey);
                      }
                      return const Icon(Icons.error_outline,
                          color: Colors.red);
                    },
                  ),
                ],
              ),

              // ── Почасовой прогноз ─────────────────────────────────────
              weatherAsync.maybeWhen(
                data: (w) {
                  if (w.hourly.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: [
                      const SizedBox(height: 12),
                      Divider(height: 1, color: primary.withOpacity(0.1)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 72,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: w.hourly
                              .asMap()
                              .entries
                              .where((e) => e.key % 2 == 0)
                              .take(12)
                              .length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(width: 16),
                          itemBuilder: (context, i) {
                            final filtered = w.hourly
                                .asMap()
                                .entries
                                .where((e) => e.key % 2 == 0)
                                .take(12)
                                .toList();
                            return _HourlyChip(
                              forecast: filtered[i].value,
                              offsetSeconds: w.rawTimezoneOffsetSeconds,
                              primary: primary,
                              isDark: isDark,
                              tempUnit: tempUnit,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Temp column ──────────────────────────────────────────────────────────────

class _TempColumn extends StatelessWidget {
  final Weather weather;
  final bool isDark;
  final TempUnit tempUnit;

  const _TempColumn({
    required this.weather,
    required this.isDark,
    required this.tempUnit,
  });

  @override
  Widget build(BuildContext context) {
    final age = DateTime.now().difference(weather.fetchedAt);
    final isExpired = age > DiskCacheManager.cacheDuration;
    final timeColor = isExpired
        ? (isDark ? Colors.orange[300] : Colors.orange[700])
        : (isDark ? Colors.grey[500] : Colors.grey[600]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          tempUnit.format(weather.temp),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          '${tempUnit.format(weather.tempMin)} / ${tempUnit.format(weather.tempMax)}',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isExpired) ...[
              Icon(Icons.schedule, size: 10, color: timeColor),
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
  }
}

// ─── Hourly chip ──────────────────────────────────────────────────────────────

class _HourlyChip extends StatelessWidget {
  final HourlyForecast forecast;
  final int offsetSeconds;
  final Color primary;
  final bool isDark;
  final TempUnit tempUnit;

  const _HourlyChip({
    required this.forecast,
    required this.offsetSeconds,
    required this.primary,
    required this.isDark,
    required this.tempUnit,
  });

  @override
  Widget build(BuildContext context) {
    final local = forecast.time.add(Duration(seconds: offsetSeconds));
    final timeStr = DateFormat('HH:mm').format(local);
    final subColor = isDark ? Colors.grey[500]! : Colors.grey[600]!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(timeStr, style: TextStyle(fontSize: 10, color: subColor)),
        Icon(forecast.icon, size: 18, color: primary),
        Text(
          tempUnit.format(forecast.temp),
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87),
        ),
        if (forecast.precipitationProbability > 0)
          Text(
            '${forecast.precipitationProbability}%',
            style: TextStyle(fontSize: 9, color: Colors.blue[300]),
          )
        else
          const SizedBox(height: 12),
      ],
    );
  }
}