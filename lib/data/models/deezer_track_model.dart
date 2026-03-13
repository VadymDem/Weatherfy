import 'package:weatherfy/domain/entities/deezer_track.dart';

class DeezerTrackModel extends DeezerTrack {
  const DeezerTrackModel({
    required super.id,
    required super.title,
    required super.artist,
    super.albumTitle,
    super.albumCoverUrl,
    super.previewUrl,
    required super.externalUrl,
    required super.durationSeconds,
  });

  factory DeezerTrackModel.fromJson(Map<String, dynamic> json) {
    final artist = json['artist'] as Map<String, dynamic>? ?? {};
    final album = json['album'] as Map<String, dynamic>? ?? {};

    return DeezerTrackModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      artist: artist['name'] as String? ?? 'Unknown',
      albumTitle: album['title'] as String?,
      albumCoverUrl: album['cover_medium'] as String?,
      previewUrl: json['preview'] as String?,
      externalUrl: json['link'] as String? ?? 'https://www.deezer.com',
      durationSeconds: json['duration'] as int? ?? 0,
    );
  }

  static List<DeezerTrackModel> fromJsonList(List<dynamic> json) {
    return json
        .map((e) => DeezerTrackModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}