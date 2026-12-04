import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/track.dart';
import '../../library/presentation/library_controller.dart';
import '../../settings/data/settings_controller.dart';

class DailyPicks {
  final Track? song;
  final List<Track> playlist;

  const DailyPicks({required this.song, required this.playlist});

  /// Tirage déterministe : la même journée donne toujours le même résultat
  /// (tant que la bibliothèque ne change pas). La chanson du jour n'est
  /// jamais dans la playlist du jour.
  static DailyPicks compute(
    List<Track> tracks,
    int playlistSize,
    DateTime day,
  ) {
    if (tracks.isEmpty) return const DailyPicks(song: null, playlist: []);

    // Ordre de départ fixe, pour que le tirage ne dépende pas du tri affiché
    final ordered = [...tracks]..sort((a, b) => a.id.compareTo(b.id));
    final seed = day.year * 10000 + day.month * 100 + day.day;
    ordered.shuffle(Random(seed));

    return DailyPicks(
      song: ordered.first,
      playlist: ordered.skip(1).take(playlistSize).toList(),
    );
  }
}

final dailyPicksProvider = Provider<DailyPicks>((ref) {
  final tracks = ref.watch(libraryProvider.select((s) => s.tracks));
  final size = ref.watch(settingsProvider.select((s) => s.dailyPlaylistSize));
  return DailyPicks.compute(tracks, size, DateTime.now());
});
