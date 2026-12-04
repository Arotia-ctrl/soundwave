import 'package:flutter_test/flutter_test.dart';
import 'package:soundwave/core/theme/app_palette.dart';
import 'package:soundwave/core/theme/app_themes.dart';
import 'package:soundwave/features/settings/data/settings_controller.dart';

void main() {
  test('Le catalogue contient 11 thèmes aux identifiants uniques', () {
    expect(AppThemes.all.length, 11);
    expect(AppThemes.all.map((t) => t.id).toSet().length, 11);
  });

  test('Un identifiant inconnu retombe sur le thème par défaut', () {
    expect(AppThemes.byId('nimporte_quoi').id, AppThemes.defaultId);
    expect(AppThemes.byId(null).id, AppThemes.defaultId);
  });

  test('Le thème est relu depuis les réglages', () {
    expect(AppSettings.fromMap({}).themeId, AppThemes.defaultId);
    expect(
      AppSettings.fromMap({AppSettings.keyTheme: 'pure_minimal'}).themeId,
      'pure_minimal',
    );
    expect(
      AppSettings.fromMap({AppSettings.keyTheme: 'theme_supprime'}).themeId,
      AppThemes.defaultId,
    );
  });

  for (final t in AppThemes.all) {
    test('Contrastes lisibles : ${t.name}', () {
      expect(
        contrastRatio(t.textPrimary, t.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(t.textPrimary, t.surfaceSecondary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(t.textSecondary, t.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(t.textSecondary, t.surfaceSecondary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(t.highlight, t.surfaceSecondary),
        greaterThanOrEqualTo(4.5),
      );
      expect(contrastRatio(t.onPrimary, t.primary), greaterThanOrEqualTo(4.5));
      expect(
        contrastRatio(t.danger, t.surfaceSecondary),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
