import 'package:flutter_test/flutter_test.dart';
import 'package:soundwave/features/home/data/daily_picks.dart';
import 'package:soundwave/features/library/presentation/library_controller.dart';
import 'package:soundwave/features/settings/data/settings_controller.dart';
import 'package:soundwave/shared/models/track.dart';

Track track(int id, int durationMs) => Track(
  id: id,
  filePath: '',
  fileName: '$id.mp3',
  title: 'Titre $id',
  artist: 'Artiste',
  mainArtist: 'Artiste',
  album: 'Album',
  genre: 'Genre',
  durationMs: durationMs,
  fileSize: 0,
  dateAdded: 0,
  dateModified: 0,
  metadataSource: 'metadata',
);

List<int> ids(List<Track> tracks) => tracks.map((t) => t.id).toList();

void main() {
  group('Filtre de durée', () {
    final tracks = [
      track(1, 5000), // 5 s
      track(2, 14999),
      track(3, 15000), // pile 15 s
      track(4, 200000),
      track(5, 0), // durée inconnue
    ];

    test('Masque les fichiers plus courts que la durée choisie', () {
      expect(ids(filterByMinDuration(tracks, 15)), [3, 4, 5]);
    });

    test('Une durée à 0 désactive le filtre', () {
      expect(ids(filterByMinDuration(tracks, 0)), [1, 2, 3, 4, 5]);
    });

    test('Un fichier à durée inconnue est conservé', () {
      expect(ids(filterByMinDuration(tracks, 120)), [4, 5]);
    });
  });

  group('Chanson et playlist du jour', () {
    final library = [for (var i = 1; i <= 60; i++) track(i, 180000)];

    test('Même journée, même sélection', () {
      final a = DailyPicks.compute(library, 20, DateTime(2026, 12, 4, 8));
      final b = DailyPicks.compute(library, 20, DateTime(2026, 12, 4, 22));
      expect(a.song!.id, b.song!.id);
      expect(ids(a.playlist), ids(b.playlist));
    });

    test('Le lendemain, la sélection change', () {
      final a = DailyPicks.compute(library, 20, DateTime(2026, 12, 4));
      final b = DailyPicks.compute(library, 20, DateTime(2026, 12, 5));
      expect(ids(a.playlist), isNot(ids(b.playlist)));
    });

    test(
      'La taille demandée est respectée, sans doublon ni chanson du jour',
      () {
        final picks = DailyPicks.compute(library, 20, DateTime(2026, 12, 4));
        expect(picks.playlist.length, 20);
        expect(ids(picks.playlist).toSet().length, 20);
        expect(ids(picks.playlist), isNot(contains(picks.song!.id)));
      },
    );

    test('Une petite bibliothèque donne une playlist plus courte', () {
      final small = [track(1, 180000), track(2, 180000), track(3, 180000)];
      final picks = DailyPicks.compute(small, 20, DateTime(2026, 12, 4));
      expect(picks.playlist.length, 2);
    });

    test('Bibliothèque vide : pas de chanson du jour', () {
      final picks = DailyPicks.compute([], 20, DateTime(2026, 12, 4));
      expect(picks.song, isNull);
      expect(picks.playlist, isEmpty);
    });
  });

  group('Réglages de l\'accueil et du filtre', () {
    test('Valeurs par défaut : 15 secondes et 20 morceaux', () {
      final s = AppSettings.fromMap({});
      expect(s.minDurationSeconds, 15);
      expect(s.dailyPlaylistSize, 20);
    });

    test('Les valeurs hors limites sont ramenées dans la plage', () {
      final s = AppSettings.fromMap({
        AppSettings.keyMinDuration: '999',
        AppSettings.keyDailySize: '3',
      });
      expect(s.minDurationSeconds, 120);
      expect(s.dailyPlaylistSize, 5);

      final t = AppSettings.fromMap({
        AppSettings.keyMinDuration: '-5',
        AppSettings.keyDailySize: '500',
      });
      expect(t.minDurationSeconds, 0);
      expect(t.dailyPlaylistSize, 100);
    });
  });
}
