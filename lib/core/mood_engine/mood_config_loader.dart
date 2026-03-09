import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class MoodConfigLoader {
  static Future<Map<String, dynamic>> loadBaseConfig() async {
    final jsonString = await rootBundle.loadString('assets/config/mood/base.json');
    return jsonDecode(jsonString);
  }

  static Future<Map<String, dynamic>> loadZoneConfig(String zoneId) async {
    final path = 'assets/config/mood/zones/$zoneId.json';
    final jsonString = await rootBundle.loadString(path);
    return jsonDecode(jsonString);
  }
}