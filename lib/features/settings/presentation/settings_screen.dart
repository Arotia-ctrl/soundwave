import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_themes.dart';
import '../../analyzer/presentation/analysis_controller.dart';
import '../../library/data/user_data_providers.dart';
import '../../library/presentation/library_controller.dart';
import '../../playlists/data/playlist_providers.dart';
import '../data/data_maintenance_repository.dart';
import '../data/settings_controller.dart';
import '../data/system_service.dart';
import 'themes_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Au retour des paramètres Android, on relit l'état des permissions
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(permissionInfoProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    bool destructive = false,
  }) async {
    final p = context.palette;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: p.danger,
                    foregroundColor: onColorFor(p.danger),
                  )
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result == true;
  }

  void _reloadUserData() {
    ref.invalidate(favoritesProvider);
    ref.invalidate(historyProvider);
    ref.invalidate(playlistsProvider);
    ref.invalidate(analysisProvider);
  }

  Future<void> _cleanOrphans() async {
    final library = ref.read(libraryProvider);
    if (library.status != LibraryStatus.ready || library.allTracks.isEmpty) {
      _toast("Lance d'abord un scan de la bibliothèque.");
      return;
    }
    final existing = {for (final t in library.allTracks) t.id};
    final repo = ref.read(dataMaintenanceProvider);

    final count = await repo.countOrphans(existing);
    if (!mounted) return;
    if (count == 0) {
      _toast('Aucune donnée orpheline.');
      return;
    }

    final ok = await _confirm(
      title: 'Nettoyer les données ?',
      message:
          '$count éléments (favoris, historique, playlists, analyses) '
          'concernent des fichiers absents de ta bibliothèque.\n\n'
          "Si tu utilises une carte SD, vérifie qu'elle est bien insérée : "
          'sinon ses morceaux apparaîtraient aussi comme absents.',
      action: 'Nettoyer',
    );
    if (!ok) return;

    await repo.purgeOrphans(existing);
    _reloadUserData();
    _toast('Données nettoyées.');
  }

  Future<void> _resetAll() async {
    if (ref.read(analysisProvider).phase == AnalysisPhase.running) {
      _toast("Suspends d'abord l'analyse (onglet Discover).");
      return;
    }
    final ok = await _confirm(
      title: 'Réinitialiser les données ?',
      message:
          'Favoris, playlists, historique, analyses et corrections '
          'manuelles seront effacés.\n\n'
          'Tes fichiers audio et tes réglages ne sont pas touchés. '
          'Cette action est définitive.',
      action: 'Tout effacer',
      destructive: true,
    );
    if (!ok) return;

    await ref.read(dataMaintenanceProvider).resetAll();
    _reloadUserData();
    _toast('Données réinitialisées.');
  }

  Future<void> _clearHistory() async {
    final ok = await _confirm(
      title: "Effacer l'historique ?",
      message: 'Les listes Recently Played et Most Played seront vidées.',
      action: 'Effacer',
    );
    if (!ok) return;
    await ref.read(historyProvider.notifier).clear();
    _toast('Historique effacé.');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final permissions = ref.watch(permissionInfoProvider).value;
    final library = ref.watch(libraryProvider);
    final analysis = ref.watch(analysisProvider);
    final analysisNotifier = ref.read(analysisProvider.notifier);
    final history = ref.watch(historyProvider);
    final system = ref.read(systemServiceProvider);

    final failedCount = analysis.results.values
        .where((r) => r.status == 'failed')
        .length;
    final plays = history.counts.values.fold<int>(0, (a, b) => a + b);
    final hiddenCount = library.allTracks.length - library.tracks.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: ListView(
        children: [
          const _Section('Apparence'),
          ListTile(
            leading: const Icon(Icons.palette_rounded),
            title: const Text('Thème'),
            subtitle: Text(AppThemes.byId(settings.themeId).name),
            trailing: Icon(Icons.chevron_right_rounded, color: p.textSecondary),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ThemesScreen())),
          ),

          const _Section('Permissions'),
          ListTile(
            leading: const Icon(Icons.library_music_rounded),
            title: const Text('Accès à la musique'),
            subtitle: Text(
              permissions == null
                  ? '…'
                  : (permissions.media ? 'Autorisé' : 'Refusé'),
            ),
            trailing: (permissions != null && !permissions.media)
                ? TextButton(
                    onPressed: () async {
                      await ref
                          .read(scannerServiceProvider)
                          .requestPermission();
                      ref.invalidate(permissionInfoProvider);
                    },
                    child: const Text('Autoriser'),
                  )
                : null,
          ),
          ListTile(
            leading: const Icon(Icons.notifications_rounded),
            title: const Text('Notifications de lecture'),
            subtitle: Text(
              permissions == null
                  ? '…'
                  : (permissions.notifications ? 'Activées' : 'Désactivées'),
            ),
            trailing: TextButton(
              onPressed: system.openNotificationSettings,
              child: const Text('Réglages'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings_applications_rounded),
            title: const Text("Paramètres Android de l'application"),
            onTap: system.openAppSettings,
          ),

          const _Section('Bibliothèque'),
          ListTile(
            leading: const Icon(Icons.refresh_rounded),
            title: const Text('Scanner maintenant'),
            subtitle: Text(
              '${library.tracks.length} morceau${library.tracks.length > 1 ? 'x' : ''}'
              '${hiddenCount > 0 ? ' · $hiddenCount masqué${hiddenCount > 1 ? 's' : ''} (trop courts)' : ''}',
            ),
            onTap: () async {
              await ref.read(libraryProvider.notifier).scan();
              _toast(
                '${ref.read(libraryProvider).tracks.length} morceaux trouvés',
              );
            },
          ),
          _SliderSetting(
            icon: Icons.filter_alt_rounded,
            title: 'Durée minimale des morceaux',
            min: 0,
            max: 120,
            step: 5,
            value: settings.minDurationSeconds,
            describe: (v) => v == 0
                ? 'Aucun filtre : tous les fichiers audio sont affichés'
                : 'Les fichiers de moins de $v s sont masqués (sonneries, notifications...)',
            onCommit: settingsNotifier.setMinDurationSeconds,
          ),

          const _Section('Accueil'),
          _SliderSetting(
            icon: Icons.wb_sunny_rounded,
            title: 'Taille de la playlist du jour',
            min: 5,
            max: 100,
            step: 5,
            value: settings.dailyPlaylistSize,
            describe: (v) => '$v morceaux',
            onCommit: settingsNotifier.setDailyPlaylistSize,
          ),

          const _Section('Lecture'),
          SwitchListTile(
            secondary: const Icon(Icons.restore_rounded),
            title: const Text('Reprendre la lecture au lancement'),
            subtitle: const Text('Retrouve le dernier morceau et sa position'),
            value: settings.resumePlayback,
            onChanged: settingsNotifier.setResumePlayback,
          ),
          ListTile(
            leading: const Icon(Icons.timer_rounded),
            title: const Text('Écoute comptée après'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 5, label: Text('5 s')),
                  ButtonSegment(value: 15, label: Text('15 s')),
                  ButtonSegment(value: 30, label: Text('30 s')),
                ],
                selected: {settings.historySeconds},
                onSelectionChanged: (s) =>
                    settingsNotifier.setHistorySeconds(s.first),
              ),
            ),
          ),

          const _Section('Analyse'),
          SwitchListTile(
            secondary: const Icon(Icons.graphic_eq_rounded),
            title: const Text('Analyse automatique'),
            subtitle: const Text(
              'Analyse les nouveaux morceaux dès que possible, en arrière-plan',
            ),
            value: settings.autoAnalysis,
            onChanged: settingsNotifier.setAutoAnalysis,
          ),
          ListTile(
            leading: const Icon(Icons.replay_rounded),
            title: const Text('Retenter les morceaux en échec'),
            subtitle: Text(
              failedCount == 0
                  ? 'Aucun échec'
                  : '$failedCount morceau${failedCount > 1 ? 'x' : ''}',
            ),
            enabled: failedCount > 0 && analysis.phase != AnalysisPhase.running,
            onTap: analysisNotifier.retryFailed,
          ),
          ListTile(
            leading: const Icon(Icons.calculate_rounded),
            title: const Text('Recalculer les catégories'),
            subtitle: const Text(
              'Réapplique les seuils sans réanalyser les fichiers',
            ),
            onTap: () async {
              await analysisNotifier.reclassifyAll();
              _toast('Catégories recalculées.');
            },
          ),

          const _Section('Données'),
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: const Text("Effacer l'historique d'écoute"),
            subtitle: Text(
              '$plays écoute${plays > 1 ? 's' : ''} enregistrée${plays > 1 ? 's' : ''}',
            ),
            enabled: plays > 0,
            onTap: _clearHistory,
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_rounded),
            title: const Text('Nettoyer les données orphelines'),
            subtitle: const Text(
              'Supprime ce qui concerne des fichiers disparus',
            ),
            onTap: _cleanOrphans,
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_rounded, color: p.danger),
            title: Text(
              'Réinitialiser les données locales',
              style: TextStyle(color: p.danger),
            ),
            subtitle: const Text('Favoris, playlists, historique, analyses'),
            onTap: _resetAll,
          ),

          const _Section('À propos'),
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('$appName $appVersion'),
            subtitle: Text('$appTagline\nTout reste sur ton téléphone.'),
            isThreeLine: true,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: p.highlight,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Un réglage numérique avec curseur. La valeur n'est enregistrée qu'au
/// relâchement, pour ne pas écrire dans la base à chaque pixel.
class _SliderSetting extends StatefulWidget {
  final IconData icon;
  final String title;
  final int min;
  final int max;
  final int step;
  final int value;
  final String Function(int) describe;
  final ValueChanged<int> onCommit;

  const _SliderSetting({
    required this.icon,
    required this.title,
    required this.min,
    required this.max,
    required this.step,
    required this.value,
    required this.describe,
    required this.onCommit,
  });

  @override
  State<_SliderSetting> createState() => _SliderSettingState();
}

class _SliderSettingState extends State<_SliderSetting> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final current = (_drag ?? widget.value.toDouble())
        .clamp(widget.min.toDouble(), widget.max.toDouble())
        .toDouble();

    return ListTile(
      leading: Icon(widget.icon),
      title: Text(widget.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.describe(current.round())),
          Slider(
            value: current,
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: (widget.max - widget.min) ~/ widget.step,
            label: '${current.round()}',
            onChanged: (v) => setState(() => _drag = v),
            onChangeEnd: (v) {
              widget.onCommit(v.round());
              setState(() => _drag = null);
            },
          ),
        ],
      ),
    );
  }
}
