import 'package:flutter/material.dart';

/// Rapport de contraste WCAG entre deux couleurs (de 1 à 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Noir ou blanc, selon ce qui se lit le mieux sur [background].
Color onColorFor(Color background) {
  const white = Color(0xFFFFFFFF);
  const black = Color(0xFF000000);
  return contrastRatio(white, background) >= contrastRatio(black, background)
      ? white
      : black;
}

/// Rapproche [color] du noir ou du blanc jusqu'à atteindre [minRatio]
/// sur [background]. La teinte reste la même.
Color ensureContrast(Color color, Color background, double minRatio) {
  if (contrastRatio(color, background) >= minRatio) return color;
  final target = onColorFor(background);
  for (var step = 1; step <= 20; step++) {
    final candidate = Color.lerp(color, target, step / 20)!;
    if (contrastRatio(candidate, background) >= minRatio) return candidate;
  }
  return target;
}

/// Toutes les couleurs d'un thème. Les écrans ne lisent jamais une couleur
/// en dur : ils passent par `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final String id;
  final String name;
  final String description;
  final Brightness brightness;

  // Tokens du cahier des charges
  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color icon;
  final Color divider;
  final Color playerBackground;
  final Color progressTrack;
  final Color progressActive;
  final Color navigationBackground;

  // Dérivés automatiques (lisibilité)
  final Color onPrimary; // texte et icônes posés sur `primary`
  final Color highlight; // accent assez contrasté pour du texte ou une icône
  final Color danger; // actions destructives

  const AppPalette._({
    required this.id,
    required this.name,
    required this.description,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.icon,
    required this.divider,
    required this.playerBackground,
    required this.progressTrack,
    required this.progressActive,
    required this.navigationBackground,
    required this.onPrimary,
    required this.highlight,
    required this.danger,
  });

  /// Les tokens optionnels reçoivent une valeur par défaut cohérente.
  factory AppPalette({
    required String id,
    required String name,
    required String description,
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceSecondary,
    required Color primary,
    required Color accent,
    required Color textPrimary,
    required Color textSecondary,
    Color? secondary,
    Color? icon,
    Color? divider,
    Color? playerBackground,
    Color? progressTrack,
    Color? progressActive,
    Color? navigationBackground,
  }) {
    // surfaceSecondary est la surface la plus éloignée du texte : si le
    // contraste est bon dessus, il l'est aussi sur les autres surfaces.
    final readableText = ensureContrast(textPrimary, surfaceSecondary, 4.5);
    final readableSecondary =
        ensureContrast(textSecondary, surfaceSecondary, 4.5);
    final highlight = ensureContrast(accent, surfaceSecondary, 4.5);
    final danger = ensureContrast(
      brightness == Brightness.dark
          ? const Color(0xFFFF6B6B)
          : const Color(0xFFD64545),
      surfaceSecondary,
      4.5,
    );

    return AppPalette._(
      id: id,
      name: name,
      description: description,
      brightness: brightness,
      background: background,
      surface: surface,
      surfaceSecondary: surfaceSecondary,
      primary: primary,
      secondary: secondary ?? Color.lerp(primary, accent, 0.5)!,
      accent: accent,
      textPrimary: readableText,
      textSecondary: readableSecondary,
      icon: icon ?? highlight,
      divider: divider ?? readableText.withValues(alpha: 0.12),
      playerBackground: playerBackground ?? background,
      progressTrack: progressTrack ?? readableText.withValues(alpha: 0.18),
      progressActive: progressActive ?? highlight,
      navigationBackground: navigationBackground ?? surface,
      onPrimary: onColorFor(primary),
      highlight: highlight,
      danger: danger,
    );
  }

  @override
  AppPalette copyWith() => this;

  // Le changement de thème est instantané : pas d'interpolation.
  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      (other is AppPalette && t >= 0.5) ? other : this;
}

extension PaletteContext on BuildContext {
  /// Palette du thème actif. Les widgets qui l'utilisent se mettent à jour
  /// tout seuls quand le thème change.
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}