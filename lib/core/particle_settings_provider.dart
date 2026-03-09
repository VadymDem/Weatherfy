import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:weatherfy/core/theme/particle_settings.dart';

final particleSettingsProvider =
StateNotifierProvider<ParticleSettingsNotifier, ParticleSettings>(
        (ref) => ParticleSettingsNotifier());

class ParticleSettingsNotifier extends StateNotifier<ParticleSettings> {
  ParticleSettingsNotifier()
      : super(ParticleSettings(speed: 1.0, count: 60, size: 8.0)) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('particle_settings');
    if (jsonStr != null) {
      state = ParticleSettings.fromJson(jsonDecode(jsonStr));
    }
  }


  Future<void> update({
    double? speed,
    int? count,
    double? size,
    bool? enabled, // ← добавьте параметр
  }) async {
    state = ParticleSettings(
      speed: speed ?? state.speed,
      count: count ?? state.count,
      size: size ?? state.size,
      enabled: enabled ?? state.enabled, // ← используем
    );
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('particle_settings', jsonEncode(state.toJson()));
  }
}
