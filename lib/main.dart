import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'core/navigation/main_shell.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_themes.dart';
import 'features/analyzer/presentation/analysis_controller.dart';
import 'features/library/data/user_data_providers.dart';
import 'features/library/presentation/library_controller.dart';
import 'features/player/data/playback_persistence.dart';
import 'features/settings/data/preferences_repository.dart';
import 'features/settings/data/settings_controller.dart';
import 'features/splash/presentation/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Réglages lus avant la première image : le thème choisi s'applique
  // dès le démarrage, sans flash de l'ancien thème.
  var initialSettings = const AppSettings();
  try {
    initialSettings =
        AppSettings.fromMap(await PreferencesRepository().loadAll());
  } catch (_) {}

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ares.soundwave.channel.audio',
    androidNotificationChannelName: 'SOUNDWAVE',
    androidNotificationOngoing: true,
  );

  runApp(
    ProviderScope(
      overrides: [initialSettingsProvider.overrideWithValue(initialSettings)],
      child: const SoundwaveApp(),
    ),
  );
}

class SoundwaveApp extends ConsumerWidget {
  final bool showSplash;
  const SoundwaveApp({super.key, this.showSplash = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Services d'arrière-plan : historique, rescan, reprise, analyse auto
    ref.watch(historyRecorderProvider);
    ref.watch(libraryAutoRefreshProvider);
    ref.watch(playbackPersistenceProvider);
    ref.watch(autoAnalysisProvider);

    // Seul le changement de thème reconstruit l'application
    final themeId = ref.watch(settingsProvider.select((s) => s.themeId));

    return MaterialApp(
      title: 'SOUNDWAVE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(AppThemes.byId(themeId)),
      themeAnimationDuration: Duration.zero, // changement instantané
      home: showSplash ? const SplashGate() : const MainShell(),
    );
  }
}