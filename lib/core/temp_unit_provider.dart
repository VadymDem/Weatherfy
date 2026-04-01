import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TempUnit { celsius, fahrenheit }

class TempUnitNotifier extends Notifier<TempUnit> {
  static const _key = 'temp_unit';

  @override
  TempUnit build() {
    _load();
    return TempUnit.celsius;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'fahrenheit') {
      state = TempUnit.fahrenheit;
    }
  }

  Future<void> setUnit(TempUnit unit) async {
    state = unit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, unit.name);
  }
}

final tempUnitProvider =
NotifierProvider<TempUnitNotifier, TempUnit>(TempUnitNotifier.new);

// ─── Хелпер ───────────────────────────────────────────────────────────────────

extension TempUnitExt on TempUnit {
  String get label => this == TempUnit.celsius ? 'Цельсий' : 'Фаренгейт';
  String get symbol => this == TempUnit.celsius ? '°C' : '°F';

  double convert(double celsius) =>
      this == TempUnit.fahrenheit ? celsius * 9 / 5 + 32 : celsius;

  String format(double celsius) =>
      '${convert(celsius).toInt()}°';
}