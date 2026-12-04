import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_themes.dart';
import 'preferences_repository.dart';

class AppSettings {
  static const keyResume = 'settings.resume_playback';
  static const keyHistorySeconds = 'settings.history_seconds';
  static const keyAutoAnalysis = 'settings.auto_analysis';
  static const keyTheme = 'settings.theme';
  static const keyMinDuration = 'settings.min_duration_seconds';
  static const keyDailySize = 'settings.daily_playlist_size';
  static const allowedHistorySeconds = [5, 15, 30];

  final bool resumePlayback;
  final int historySeconds;
  final bool autoAnalysis;
  final String themeId;

  /// Les fichiers audio plus courts sont masqués (0 = aucun filtre).
  final int minDurationSeconds;

  /// Nombre de morceaux de la playlist du jour.
  final int dailyPlaylistSize;

  const AppSettings({
    this.resumePlayback = true,
    this.historySeconds = 15,
    this.autoAnalysis = false,
    this.themeId = AppThemes.defaultId,
    this.minDurationSeconds = 15,
    this.dailyPlaylistSize = 20,
  });

  static int _clampInt(String? raw, int fallback, int min, int max) {
    final v = int.tryParse(raw ?? '');
    if (v == null) return fallback;
    return v < min ? min : (v > max ? max : v);
  }

  factory AppSettings.fromMap(Map<String, String> map) {
    final seconds = int.tryParse(map[keyHistorySeconds] ?? '');
    final theme = map[keyTheme];
    return AppSettings(
      resumePlayback: map[keyResume] != '0',
      historySeconds: allowedHistorySeconds.contains(seconds) ? seconds! : 15,
      autoAnalysis: map[keyAutoAnalysis] == '1',
      themeId: AppThemes.isKnown(theme) ? theme! : AppThemes.defaultId,
      minDurationSeconds: _clampInt(map[keyMinDuration], 15, 0, 120),
      dailyPlaylistSize: _clampInt(map[keyDailySize], 20, 5, 100),
    );
  }

  AppSettings copyWith({
    bool? resumePlayback,
    int? historySeconds,
    bool? autoAnalysis,
    String? themeId,
    int? minDurationSeconds,
    int? dailyPlaylistSize,
  }) {
    return AppSettings(
      resumePlayback: resumePlayback ?? this.resumePlayback,
      historySeconds: historySeconds ?? this.historySeconds,
      autoAnalysis: autoAnalysis ?? this.autoAnalysis,
      themeId: themeId ?? this.themeId,
      minDurationSeconds: minDurationSeconds ?? this.minDurationSeconds,
      dailyPlaylistSize: dailyPlaylistSize ?? this.dailyPlaylistSize,
    );
  }
}

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepository(),
);

/// Réglages lus avant l'affichage de la première image (voir main.dart).
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  PreferencesRepository get _repo => ref.read(preferencesRepositoryProvider);

  @override
  AppSettings build() {
    Future.microtask(_load);
    return ref.read(initialSettingsProvider);
  }

  Future<void> _load() async {
    try {
      state = AppSettings.fromMap(await _repo.loadAll());
    } catch (e) {
      debugPrint('Réglages : $e');
    }
  }

  Future<void> setResumePlayback(bool value) => _update(
    state.copyWith(resumePlayback: value),
    {AppSettings.keyResume: value ? '1' : '0'},
  );

  Future<void> setHistorySeconds(int value) => _update(
    state.copyWith(historySeconds: value),
    {AppSettings.keyHistorySeconds: '$value'},
  );

  Future<void> setAutoAnalysis(bool value) => _update(
    state.copyWith(autoAnalysis: value),
    {AppSettings.keyAutoAnalysis: value ? '1' : '0'},
  );

  /// Appliqué immédiatement, puis sauvegardé.
  Future<void> setThemeId(String id) =>
      _update(state.copyWith(themeId: id), {AppSettings.keyTheme: id});

  Future<void> setMinDurationSeconds(int value) => _update(
    state.copyWith(minDurationSeconds: value),
    {AppSettings.keyMinDuration: '$value'},
  );

  Future<void> setDailyPlaylistSize(int value) => _update(
    state.copyWith(dailyPlaylistSize: value),
    {AppSettings.keyDailySize: '$value'},
  );

  Future<void> _update(AppSettings next, Map<String, String> values) async {
    state = next;
    try {
      await _repo.setAll(values);
    } catch (e) {
      debugPrint('Réglages : $e');
    }
  }
}
