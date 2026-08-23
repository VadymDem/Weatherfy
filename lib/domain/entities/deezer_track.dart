class DeezerTrack {
  final int id;
  final String title;
  final String artist;
  final String? albumTitle;
  final String? albumCoverUrl;
  final String? previewUrl;
  final String externalUrl;
  final int durationSeconds;

  const DeezerTrack({
    required this.id,
    required this.title,
    required this.artist,
    this.albumTitle,
    this.albumCoverUrl,
    this.previewUrl,
    required this.externalUrl,
    required this.durationSeconds,
  });

  String get durationFormatted {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}