import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:weatherfy/core/constants/api_constants.dart';
import 'package:weatherfy/core/mood_engine/mood_model.dart';
import 'package:weatherfy/domain/entities/deezer_track.dart';

final deezerRecommendationsProvider =
FutureProvider.family<List<DeezerTrack>, MoodModel>((ref, mood) async {
  final uri =
  Uri.parse('${ApiConstants.backendBaseUrl}/music').replace(queryParameters: {
    'energy': mood.energy.toString(),
    'valence': mood.valence.toString(),
    'limit': '20',
  });

  final response = await http.get(uri);

  if (response.statusCode != 200) {
    throw Exception('Ошибка загрузки музыки: ${response.statusCode}');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final tracks = json['tracks'] as List<dynamic>? ?? [];

  return tracks.map((t) {
    final m = t as Map<String, dynamic>;
    return DeezerTrack(
      id: (m['id'] as num).toInt(),
      title: m['title'] as String,
      artist: m['artist'] as String,
      previewUrl: m['preview_url'] as String?,
      albumCoverUrl: m['album_cover_url'] as String?,
      externalUrl: m['external_url'] as String,
      durationSeconds: (m['duration_seconds'] as num?)?.toInt() ?? 0,
    );
  }).toList();
});