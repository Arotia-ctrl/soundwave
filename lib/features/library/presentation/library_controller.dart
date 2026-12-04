import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/track.dart';
import '../../scanner/data/scanner_service.dart';
import '../../settings/data/settings_controller.dart';

enum LibraryStatus { loading, ready, permissionDenied, error }

enum SortMode { title, artist, album, duration, dateAdded, dateModified }

class TrackGroup {
  final String name;
  final List<Track> tracks;
  const TrackGroup(this.name, this.tracks);
}

/// Retire les fichiers plus courts que [minSeconds] (sonneries, notifications...).
/// Un fichier à durée inconnue est conservé : mieux vaut un son de trop
/// qu'une vraie chanson cachée.
List<Track> filterByMinDuration(List<Track> tracks, int minSeconds) {
  if (minSeconds <= 0) return tracks;
  final minMs = minSeconds * 1000;
  return [
    for (final t in tracks)
      if (t.durationMs <= 0 || t.durationMs >= minMs) t,
  ];
}

class LibraryState {
  final LibraryStatus status;

  /// Tous les fichiers audio trouvés sur le téléphone.
  final List<Track> allTracks;

  /// Ceux qui sont affichés dans l'application (après le filtre de durée).
  final List<Track> tracks;

  final String query;
  final SortMode sort;
  final bool ascending;
  final String? error;

  const LibraryState({
    this.status = LibraryStatus.loading,
    this.allTracks = const [],
    this.tracks = const [],
    this.query = '',
    this.sort = SortMode.title,
    this.ascending = true,
    this.error,
  });

  LibraryState copyWith({
    LibraryStatus? status,
    List<Track>? allTracks,
    List<Track>? tracks,
    String? query,
    SortMode? sort,
    bool? ascending,
    String? error,
  }) {
    return LibraryState(
      status: status ?? this.status,
      allTracks: allTracks ?? this.allTracks,
      tracks: tracks ?? this.tracks,
      query: query ?? this.query,
      sort: sort ?? this.sort,
      ascending: ascending ?? this.ascending,
      error: error,
    );
  }

  List<Track> get visibleTracks {
    final q = query.trim().toLowerCase();
    final list = q.isEmpty
        ? List<Track>.of(tracks)
        : tracks.where((t) {
            return t.title.toLowerCase().contains(q) ||
                t.artist.toLowerCase().contains(q) ||
                t.album.toLowerCase().contains(q) ||
                t.genre.toLowerCase().contains(q);
          }).toList();

    int compare(Track a, Track b) {
      switch (sort) {
        case SortMode.title:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case SortMode.artist:
          return a.mainArtist.toLowerCase().compareTo(
            b.mainArtist.toLowerCase(),
          );
        case SortMode.album:
          return a.album.toLowerCase().compareTo(b.album.toLowerCase());
        case SortMode.duration:
          return a.durationMs.compareTo(b.durationMs);
        case SortMode.dateAdded:
          return a.dateAdded.compareTo(b.dateAdded);
        case SortMode.dateModified:
          return a.dateModified.compareTo(b.dateModified);
      }
    }

    list.sort((a, b) => ascending ? compare(a, b) : compare(b, a));
    return list;
  }

  List<TrackGroup> get artistGroups => _group((t) => t.mainArtist);

  List<TrackGroup> get albumGroups => _group((t) => t.album);

  List<TrackGroup> _group(String Function(Track) keyOf) {
    final map = <String, List<Track>>{};
    final names = <String, String>{};
    for (final t in visibleTracks) {
      final name = keyOf(t);
      final key = name.toLowerCase();
      names.putIfAbsent(key, () => name);
      map.putIfAbsent(key, () => []).add(t);
    }
    final groups = map.entries
        .map((e) => TrackGroup(names[e.key]!, e.value))
        .toList();
    groups.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return groups;
  }
}

final scannerServiceProvider = Provider<ScannerService>(
  (ref) => ScannerService(),
);

final libraryProvider = NotifierProvider<LibraryController, LibraryState>(
  LibraryController.new,
);

class LibraryController extends Notifier<LibraryState> {
  @override
  LibraryState build() {
    // Le filtre de durée se réapplique dès qu'on le règle dans Settings
    ref.listen(settingsProvider.select((s) => s.minDurationSeconds), (
      previous,
      next,
    ) {
      state = state.copyWith(
        tracks: filterByMinDuration(state.allTracks, next),
      );
    });

    Future.microtask(scan);
    return const LibraryState();
  }

  Future<void> scan({bool silent = false}) async {
    final scanner = ref.read(scannerServiceProvider);
    if (!silent) state = state.copyWith(status: LibraryStatus.loading);
    try {
      final granted = silent
          ? await scanner.hasPermission()
          : await scanner.requestPermission();
      if (!granted) {
        if (!silent) {
          state = state.copyWith(status: LibraryStatus.permissionDenied);
        }
        return;
      }
      final all = await scanner.scan();
      final minSeconds = ref.read(settingsProvider).minDurationSeconds;
      state = state.copyWith(
        status: LibraryStatus.ready,
        allTracks: all,
        tracks: filterByMinDuration(all, minSeconds),
      );
    } catch (e) {
      if (!silent) {
        state = state.copyWith(
          status: LibraryStatus.error,
          error: e.toString(),
        );
      }
    }
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  void setSort(SortMode sort) {
    if (sort == state.sort) {
      state = state.copyWith(ascending: !state.ascending);
    } else {
      state = state.copyWith(sort: sort, ascending: true);
    }
  }
}

/// Relance un scan silencieux quand l'app revient au premier plan : nouveaux
/// morceaux, fichiers supprimés, retour depuis les paramètres Android.
final libraryAutoRefreshProvider = Provider<void>((ref) {
  final listener = AppLifecycleListener(
    onResume: () => ref.read(libraryProvider.notifier).scan(silent: true),
  );
  ref.onDispose(listener.dispose);
});
