import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weatherfy/core/deezer_provider.dart';
import 'package:weatherfy/core/mood_engine/mood_model.dart';
import 'package:weatherfy/core/mood_engine/mood_provider.dart';
import 'package:weatherfy/domain/entities/city.dart';
import 'package:weatherfy/domain/entities/deezer_track.dart';

// ─── Один глобальный плеер для всего экрана ──────────────────────────────────

class _PlayerNotifier extends Notifier<int?> {
  AudioPlayer? _player;

  @override
  int? build() {
    ref.onDispose(() {
      _player?.dispose();
      _player = null;
    });
    return null;
  }

  AudioPlayer _getPlayer() => _player ??= AudioPlayer();

  Future<void> play(int trackId, String url) async {
    final player = _getPlayer();
    try {
      await player.stop();
      state = trackId;
      await player.setUrl(url);
      await player.play();
      player.playerStateStream.listen((s) {
        if (s.processingState == ProcessingState.completed) {
          state = null;
        }
      });
    } catch (e) {
      debugPrint('🎵 Player error: $e');
      state = null;
    }
  }

  Future<void> stop() async {
    await _player?.stop();
    state = null;
  }
}

final _playerProvider =
NotifierProvider<_PlayerNotifier, int?>(_PlayerNotifier.new);

// ─── Экран ────────────────────────────────────────────────────────────────────

class MusicScreen extends ConsumerWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodAsync = ref.watch(moodProvider);
    final homeCity = ref.watch(homeCityProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: moodAsync.when(
        loading: () => const _LoadingView(),
        error: (e, _) => _ErrorView(message: e.toString()),
        data: (mood) {
          if (mood == null) return const _EmptyView();
          return _MusicContent(mood: mood, homeCity: homeCity);
        },
      ),
    );
  }
}

// ─── Контент ──────────────────────────────────────────────────────────────────

class _MusicContent extends ConsumerWidget {
  final MoodModel mood;
  final City? homeCity;

  const _MusicContent({required this.mood, required this.homeCity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracksAsync = ref.watch(deezerRecommendationsProvider(mood));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Музыка дня'),
        centerTitle: false,
        actions: [
          if (homeCity != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _HomeCityChip(city: homeCity!),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Подзаголовок ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Text(
              'Треки подобраны по погоде и настроению дня.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.6),
              ),
            ),
          ),

          // ── Треки ───────────────────────────────────────────────────────
          Expanded(
            child: tracksAsync.when(
              loading: () =>
              const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorView(message: e.toString()),
              data: (tracks) {
                if (tracks.isEmpty) return const _EmptyTracksView();
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 32),
                  itemCount: tracks.length,
                  itemBuilder: (context, index) =>
                      _TrackTile(track: tracks[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Home city chip ───────────────────────────────────────────────────────────

class _HomeCityChip extends StatelessWidget {
  final City city;
  const _HomeCityChip({required this.city});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.home,
              size: 13, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            city.displayName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Track tile ───────────────────────────────────────────────────────────────

class _TrackTile extends ConsumerWidget {
  final DeezerTrack track;
  const _TrackTile({required this.track});

  void _openDeezer() async {
    final uri = Uri.parse(track.externalUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeId = ref.watch(_playerProvider);
    final isPlaying = activeId == track.id;
    final hasPreview = track.previewUrl != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.85),
          borderRadius: BorderRadius.circular(16),
          border: isPlaying
              ? Border.all(
            color: Theme.of(context)
                .colorScheme
                .primary
                .withOpacity(0.5),
            width: 1.5,
          )
              : null,
        ),
        child: ListTile(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: track.albumCoverUrl != null
                ? Image.network(
              track.albumCoverUrl!,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _PlaceholderAlbum(),
            )
                : const _PlaceholderAlbum(),
          ),
          title: Text(
            track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            track.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasPreview)
                IconButton(
                  onPressed: () {
                    if (isPlaying) {
                      ref.read(_playerProvider.notifier).stop();
                    } else {
                      ref
                          .read(_playerProvider.notifier)
                          .play(track.id, track.previewUrl!);
                    }
                  },
                  icon: Icon(
                    isPlaying
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                    size: 28,
                    color: isPlaying
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context)
                        .iconTheme
                        .color
                        ?.withOpacity(0.7),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _openDeezer,
                child: Icon(
                  Icons.open_in_new,
                  size: 18,
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withOpacity(0.5),
                ),
              ),
            ],
          ),
          onTap: () {
            if (!hasPreview) {
              _openDeezer();
              return;
            }
            if (isPlaying) {
              ref.read(_playerProvider.notifier).stop();
            } else {
              ref
                  .read(_playerProvider.notifier)
                  .play(track.id, track.previewUrl!);
            }
          },
        ),
      ),
    );
  }
}

class _PlaceholderAlbum extends StatelessWidget {
  const _PlaceholderAlbum();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.music_note,
          size: 22, color: Theme.of(context).colorScheme.primary),
    );
  }
}

// ─── Состояния ────────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_city_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            'Добавьте домашний город\nчтобы получить музыкальные рекомендации',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTracksView extends StatelessWidget {
  const _EmptyTracksView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Треки не найдены,\nпопробуйте позже',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.color
              ?.withOpacity(0.5),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.error.withOpacity(0.6)),
            const SizedBox(height: 16),
            Text(
              'Не удалось загрузить треки',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}