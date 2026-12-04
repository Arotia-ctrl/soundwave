import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_palette.dart';
import '../../../shared/models/track.dart';
import '../../../shared/widgets/track_artwork.dart';
import '../../library/presentation/library_controller.dart';
import '../../player/data/player_providers.dart';
import '../../playlists/data/playlist_providers.dart';
import '../../playlists/presentation/playlist_detail_screen.dart';
import '../data/daily_picks.dart';

void _openAuto(BuildContext context, String key) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => PlaylistDetailScreen(autoKey: key)));
}

void _openPlaylist(BuildContext context, int id) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: id)),
  );
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Au retour dans l'app, on vérifie si on est passé à un nouveau jour
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(dailyPicksProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(libraryProvider.select((s) => s.status));
    final picks = ref.watch(dailyPicksProvider);
    final autos = ref.watch(autoPlaylistsProvider);
    final playlists = ref.watch(playlistsProvider);

    if (status == LibraryStatus.loading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: context.palette.highlight),
        ),
      );
    }

    final song = picks.song;
    if (song == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                status == LibraryStatus.permissionDenied
                    ? "Autorise l'accès à ta musique dans l'onglet Library pour voir ton accueil."
                    : 'Aucun morceau à afficher pour le moment.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    List<Track> tracksOf(String key) {
      for (final a in autos) {
        if (a.key == key) return a.tracks;
      }
      return const [];
    }

    // Raccourcis : playlists automatiques (sauf celle du jour, qui a sa carte)
    // et les deux dernières playlists créées
    final quick = <_QuickItem>[
      for (final a in autos)
        if (a.key != 'daily')
          _QuickItem(a.name, a.icon, () => _openAuto(context, a.key)),
      for (final pl in playlists.reversed.take(2))
        _QuickItem(
          pl.name,
          Icons.queue_music_rounded,
          () => _openPlaylist(context, pl.id),
        ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            _HeroCard(picks: picks),
            const SizedBox(height: 20),
            const _SectionTitle('Accès rapide'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.0,
              children: [for (final q in quick) _QuickTile(item: q)],
            ),
            const SizedBox(height: 20),
            _DailyPlaylistCard(picks: picks),
            _Carousel(
              title: 'Écoutés récemment',
              tracks: tracksOf('recent'),
              onSeeAll: () => _openAuto(context, 'recent'),
            ),
            _Carousel(
              title: 'Tes favoris',
              tracks: tracksOf('favorites'),
              onSeeAll: () => _openAuto(context, 'favorites'),
            ),
            _Carousel(
              title: 'Ajoutés récemment',
              tracks: tracksOf('added'),
              onSeeAll: () => _openAuto(context, 'added'),
            ),
            _Carousel(
              title: 'Les plus écoutés',
              tracks: tracksOf('most'),
              onSeeAll: () => _openAuto(context, 'most'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// La chanson du jour : pochette en grand, étiquette et bouton lecture.
class _HeroCard extends ConsumerWidget {
  final DailyPicks picks;
  const _HeroCard({required this.picks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final song = picks.song!;
    final service = ref.read(playerServiceProvider);

    // La chanson du jour est suivie de la playlist du jour
    void play() => service.playQueue([song, ...picks.playlist], 0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Pochette carrée recadrée au centre
              LayoutBuilder(
                builder: (context, c) => OverflowBox(
                  minWidth: c.maxWidth,
                  maxWidth: c.maxWidth,
                  minHeight: c.maxWidth,
                  maxHeight: c.maxWidth,
                  child: TrackArtwork(
                    trackId: song.id,
                    size: c.maxWidth,
                    radius: 0,
                    pixelSize: 800,
                  ),
                ),
              ),
              // Voile sombre pour garder le texte lisible, quelle que soit la pochette
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.3, 1],
                  ),
                ),
              ),
              Positioned.fill(child: InkWell(onTap: play)),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'CHANSON DU JOUR',
                    style: TextStyle(
                      color: p.onPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 84,
                bottom: 16,
                child: IgnorePointer(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 14,
                child: Material(
                  color: p.primary,
                  shape: const CircleBorder(),
                  elevation: 6,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: play,
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 34,
                        color: p.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickItem {
  final String name;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickItem(this.name, this.icon, this.onTap);
}

class _QuickTile extends StatelessWidget {
  final _QuickItem item;
  const _QuickTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surfaceSecondary,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 52,
              color: p.primary.withValues(alpha: 0.25),
              child: Icon(item.icon, color: p.highlight),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

/// La playlist du jour : collage de pochettes, lecture et mode aléatoire.
class _DailyPlaylistCard extends ConsumerWidget {
  final DailyPicks picks;
  const _DailyPlaylistCard({required this.picks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (picks.playlist.isEmpty) return const SizedBox.shrink();

    final p = context.palette;
    final service = ref.read(playerServiceProvider);
    final tracks = picks.playlist;
    final n = tracks.length;

    Widget cell(int i) => i < n
        ? TrackArtwork(
            trackId: tracks[i].id,
            size: 42,
            radius: 6,
            pixelSize: 96,
          )
        : const SizedBox(width: 42, height: 42);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Material(
        color: p.surfaceSecondary,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openAuto(context, 'daily'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Column(
                  children: [
                    Row(children: [cell(0), const SizedBox(width: 4), cell(1)]),
                    const SizedBox(height: 4),
                    Row(children: [cell(2), const SizedBox(width: 4), cell(3)]),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PLAYLIST DU JOUR',
                        style: TextStyle(
                          color: p.highlight,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$n morceau${n > 1 ? 'x' : ''}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Renouvelée chaque jour',
                        style: TextStyle(color: p.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () => service.playQueue(tracks, 0),
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 20,
                            ),
                            label: const Text('Lecture'),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'Aléatoire',
                            icon: Icon(
                              Icons.shuffle_rounded,
                              color: p.highlight,
                            ),
                            onPressed: () async {
                              await service.playQueue(
                                tracks,
                                Random().nextInt(n),
                              );
                              await service.setShuffle(true);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Une rangée horizontale de pochettes, façon accueil Spotify.
class _Carousel extends ConsumerWidget {
  final String title;
  final List<Track> tracks;
  final VoidCallback onSeeAll;

  const _Carousel({
    required this.title,
    required this.tracks,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tracks.isEmpty) return const SizedBox.shrink();

    final shown = tracks.take(15).toList();
    final service = ref.read(playerServiceProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(onPressed: onSeeAll, child: const Text('Tout voir')),
              ],
            ),
          ),
          SizedBox(
            height: 192,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: shown.length,
              itemBuilder: (context, i) => _CoverCard(
                track: shown[i],
                onTap: () => service.playQueue(shown, i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverCard extends StatelessWidget {
  final Track track;
  final VoidCallback onTap;
  const _CoverCard({required this.track, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 140,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrackArtwork(
                trackId: track.id,
                size: 128,
                radius: 12,
                pixelSize: 256,
              ),
              const SizedBox(height: 8),
              Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                track.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
