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

class WeatherDetailModal extends ConsumerWidget {
  final City city;

  const WeatherDetailModal({super.key, required this.city});

  String _formatTime(DateTime utc, int offsetSeconds) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      weatherNotifierProvider((cityId: city.id, lat: city.lat, lon: city.lon)),
    );
    ref.watch(timeTickerProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = Theme.of(context).colorScheme.surface;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final subColor = Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
    final cardColor = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : Colors.grey[100]!;
    final primary = Theme.of(context).colorScheme.primary;
    final tempUnit = ref.watch(tempUnitProvider);

    return FractionallySizedBox(
      heightFactor: 5 / 6,
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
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
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: subColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(city.name,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  IconButton(
                    icon: Icon(Icons.close, color: textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(city.country,
                  style: TextStyle(fontSize: 16, color: subColor)),
            ),
            weatherAsync.when(
              data: (w) {
                final age = DateTime.now().difference(w.fetchedAt);
                final isExpired = age > DiskCacheManager.cacheDuration;
                final updateColor = isExpired
                    ? (isDark ? Colors.orange[300] : Colors.orange[700])
                    : subColor;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isExpired) ...[
                      Icon(Icons.schedule, size: 12, color: updateColor),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      'Обновлено: ${formatLastUpdate(w.fetchedAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: updateColor,
                        fontWeight: isExpired ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                );
              },
              loading: () => Text('Загрузка...',
                  style: TextStyle(fontSize: 12, color: subColor)),
              error: (_, __) => Text('Ошибка загрузки',
                  style: TextStyle(fontSize: 12, color: subColor)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: weatherAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) {
                  if (err is SocketException ||
                      err.toString().contains('SocketException')) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off, size: 48, color: subColor),
                        const SizedBox(height: 8),
                        Text('Нет интернета',
                            style: TextStyle(color: textColor)),
                      ],
                    );
                  }
                  return Center(
                      child: Icon(Icons.error,
                          color: Theme.of(context).colorScheme.error));
                },
                data: (w) => SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Текущая погода ─────────────────────────────────
                      Center(
                        child: Column(
                          children: [
                            Icon(w.icon, size: 72, color: primary),
                            const SizedBox(height: 8),
                            Text(tempUnit.format(w.temp),
                                style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: textColor)),
                            Text(w.description,
                                style: TextStyle(fontSize: 18, color: textColor)),
                            Text(
                              'Ощущается как ${w.feelsLike.toInt()}°',
                              style: TextStyle(color: subColor),
                            ),
                            const SizedBox(height: 10),
                            // ── Min / Max блок ─────────────────────────
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: primary.withOpacity(0.15)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.nightlight_round, size: 13, color: subColor),
                                  const SizedBox(width: 4),
                                  Text(tempUnit.format(w.tempMin),
                                      style: TextStyle(fontSize: 13, color: subColor)),
                                  const SizedBox(width: 12),
                                  Icon(Icons.wb_sunny, size: 13, color: Colors.orange[300]),
                                  const SizedBox(width: 4),
                                  Text(tempUnit.format(w.tempMax),
                                      style: TextStyle(fontSize: 13, color: textColor, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Почасовой прогноз ──────────────────────────────
                      if (w.hourly.isNotEmpty) ...[
                        Text('Почасовой прогноз',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: textColor)),
                        const SizedBox(height: 10),
                        _HourlyList(
                          hourly: w.hourly,
                          offsetSeconds: w.rawTimezoneOffsetSeconds,
                          cardColor: cardColor,
                          textColor: textColor,
                          subColor: subColor,
                          primary: primary,
                          tempUnit: tempUnit,
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── 7-дневный прогноз ──────────────────────────────
                      if (w.daily.isNotEmpty) ...[
                        Text('Прогноз на неделю',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: textColor)),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: primary.withOpacity(0.2)),
                          ),
                          child: Column(
                            children: w.daily.asMap().entries.map((entry) {
                              final i = entry.key;
                              final d = entry.value;
                              return _DailyItem(
                                forecast: d,
                                isLast: i == w.daily.length - 1,
                                textColor: textColor,
                                subColor: subColor,
                                primary: primary,
                                tempUnit: tempUnit,
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── Детали ─────────────────────────────────────────
                      Divider(color: subColor.withOpacity(0.2)),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primary.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            _DetailRow(
                              left: _DetailCell(icon: Icons.air, label: 'Ветер', value: '${w.windSpeed.toStringAsFixed(1)} м/с', subColor: subColor, textColor: textColor),
                              right: _DetailCell(icon: Icons.water_drop, label: 'Влажность', value: '${w.humidity}%', subColor: subColor, textColor: textColor),
                              dividerColor: primary,
                            ),
                            Divider(height: 1, color: primary.withOpacity(0.1)),
                            _DetailRow(
                              left: _DetailCell(icon: Icons.compress, label: 'Давление', value: '${w.pressure} мбар', subColor: subColor, textColor: textColor),
                              right: _DetailCell(icon: Icons.cloud, label: 'Облачность', value: '${w.cloudiness}%', subColor: subColor, textColor: textColor),
                              dividerColor: primary,
                            ),
                            Divider(height: 1, color: primary.withOpacity(0.1)),
                            _DetailRow(
                              left: _DetailCell(icon: Icons.grain, label: 'Осадки', value: w.precipitation > 0 ? '${w.precipitation.toStringAsFixed(1)} мм' : 'Нет', subColor: subColor, textColor: textColor),
                              right: _DetailCell(icon: Icons.public, label: 'Часовой пояс', value: _formatUtcOffset(w.rawTimezoneOffsetSeconds), subColor: subColor, textColor: textColor),
                              dividerColor: primary,
                            ),
                            Divider(height: 1, color: primary.withOpacity(0.1)),
                            // Восход и закат — в одной строке, одна ячейка
                            _SunCell(
                              sunrise: _formatTime(w.sunrise, w.rawTimezoneOffsetSeconds),
                              sunset: _formatTime(w.sunset, w.rawTimezoneOffsetSeconds),
                              subColor: subColor,
                              textColor: textColor,
                              primary: primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hourly list with day separators ─────────────────────────────────────────

class _HourlyList extends StatelessWidget {
  final List<HourlyForecast> hourly;
  final int offsetSeconds;
  final Color cardColor;
  final Color textColor;
  final Color subColor;
  final Color primary;
  final TempUnit tempUnit;

  const _HourlyList({
    required this.hourly,
    required this.offsetSeconds,
    required this.cardColor,
    required this.textColor,
    required this.subColor,
    required this.primary,
    required this.tempUnit,
  });

  @override
  Widget build(BuildContext context) {
    // Строим список элементов: либо карточка, либо разделитель дня
    final items = <Widget>[];
    int? lastDay;

    for (final forecast in hourly) {
      final local = forecast.time.add(Duration(seconds: offsetSeconds));
      final day = local.day;

      if (lastDay != null && day != lastDay) {
        // Разделитель — день недели
        final dayLabel = DateFormat('EEE, d MMM').format(local);
        items.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    dayLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      items.add(
        _HourlyItem(
          forecast: forecast,
          offsetSeconds: offsetSeconds,
          cardColor: cardColor,
          textColor: textColor,
          subColor: subColor,
          primary: primary,
          tempUnit: tempUnit,
        ),
      );

      lastDay = day;
    }

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => items[i],
      ),
    );
  }
}

// ─── Hourly item ──────────────────────────────────────────────────────────────

class _HourlyItem extends StatelessWidget {
  final HourlyForecast forecast;
  final int offsetSeconds;
  final Color cardColor;
  final Color textColor;
  final Color subColor;
  final Color primary;
  final TempUnit tempUnit;

  const _HourlyItem({
    required this.forecast,
    required this.offsetSeconds,
    required this.cardColor,
    required this.textColor,
    required this.subColor,
    required this.primary,
    required this.tempUnit,
  });

  @override
  Widget build(BuildContext context) {
    final local = forecast.time.add(Duration(seconds: offsetSeconds));
    final timeStr = DateFormat('HH:mm').format(local);

    return Container(
      width: 64,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withOpacity(0.15)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(timeStr,
              style: TextStyle(fontSize: 11, color: subColor)),
          Icon(forecast.icon, size: 20, color: primary),
          Text(tempUnit.format(forecast.temp),
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor)),
          if (forecast.precipitationProbability > 0)
            Text('${forecast.precipitationProbability}%',
                style: TextStyle(fontSize: 10, color: Colors.blue[300]))
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─── Daily item ───────────────────────────────────────────────────────────────

class _DailyItem extends StatelessWidget {
  final DailyForecast forecast;
  final bool isLast;
  final Color textColor;
  final Color subColor;
  final Color primary;
  final TempUnit tempUnit;

  const _DailyItem({
    required this.forecast,
    required this.isLast,
    required this.textColor,
    required this.subColor,
    required this.primary,
    required this.tempUnit,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = forecast.date.year == now.year &&
        forecast.date.month == now.month &&
        forecast.date.day == now.day;

    final dayStr = isToday
        ? 'Сегодня'
        : DateFormat('EEE, d MMM').format(forecast.date);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  dayStr,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              Icon(forecast.icon, size: 22, color: primary),
              const Spacer(),
              Icon(Icons.nightlight_round, size: 12, color: subColor),
              const SizedBox(width: 3),
              Text(tempUnit.format(forecast.tempMin),
                  style: TextStyle(color: subColor, fontSize: 14)),
              const SizedBox(width: 10),
              Icon(Icons.wb_sunny, size: 12, color: Colors.orange[300]),
              const SizedBox(width: 3),
              Text(tempUnit.format(forecast.tempMax),
                  style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, color: primary.withOpacity(0.1)),
      ],
    );
  }
}

// ─── Detail row / cell ────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final _DetailCell left;
  final _DetailCell right;
  final Color dividerColor;

  const _DetailRow({
    required this.left,
    required this.right,
    required this.dividerColor,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(child: left),
          VerticalDivider(width: 1, color: dividerColor.withOpacity(0.1)),
          Expanded(child: right),
        ],
      ),
    );
  }
}

class _DetailCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color subColor;
  final Color textColor;

  const _DetailCell({
    required this.icon,
    required this.label,
    required this.value,
    required this.subColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: subColor),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: subColor)),
              Text(value,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Sun cell — восход и закат в одной строке ─────────────────────────────────

class _SunCell extends StatelessWidget {
  final String sunrise;
  final String sunset;
  final Color subColor;
  final Color textColor;
  final Color primary;

  const _SunCell({
    required this.sunrise,
    required this.sunset,
    required this.subColor,
    required this.textColor,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.wb_sunny_outlined, size: 18, color: subColor),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Рассвет / Закат',
                  style: TextStyle(fontSize: 11, color: subColor)),
              Text('$sunrise  /  $sunset',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor)),
            ],
          ),
        ],
      ),
    );
  }
}