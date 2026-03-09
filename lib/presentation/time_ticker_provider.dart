import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Провайдер, который обновляется каждую минуту для пересчёта "X мин назад"
final timeTickerProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(
    const Duration(minutes: 1),
        (_) => DateTime.now(),
  );
});