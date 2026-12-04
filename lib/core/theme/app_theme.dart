import 'package:flutter/material.dart';

import 'app_palette.dart';

class AppTheme {
  AppTheme._();

  static final Map<String, ThemeData> _cache = {};

  /// Construit chaque thème une seule fois.
  static ThemeData of(AppPalette p) => _cache.putIfAbsent(p.id, () => build(p));

  static ThemeData build(AppPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.secondary,
      onSecondary: onColorFor(p.secondary),
      // Fond des éléments sélectionnés (chips, segments)
      secondaryContainer:
          Color.alphaBlend(p.primary.withValues(alpha: 0.28), p.surface),
      onSecondaryContainer: p.textPrimary,
      error: p.danger,
      onError: onColorFor(p.danger),
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceTint: Colors.transparent,
      // Dialogues, menus et feuilles du bas utilisent ces rôles
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surfaceSecondary,
      surfaceContainerHigh: p.surfaceSecondary,
      surfaceContainerHighest: p.surfaceSecondary,
      outline: p.textSecondary.withValues(alpha: 0.6),
      outlineVariant: p.divider,
      inverseSurface: p.textPrimary,
      onInverseSurface: p.background,
      inversePrimary: p.highlight,
    );

    final baseText =
        ThemeData(useMaterial3: true, brightness: p.brightness).textTheme.apply(
              bodyColor: p.textPrimary,
              displayColor: p.textPrimary,
            );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      dividerColor: p.divider,
      textTheme: baseText.copyWith(
        headlineSmall:
            baseText.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      iconTheme: IconThemeData(color: p.icon),
      extensions: <ThemeExtension<dynamic>>[p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.navigationBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Color.alphaBlend(
            p.primary.withValues(alpha: 0.22), p.navigationBackground),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? p.highlight : p.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? p.highlight : p.textSecondary,
          );
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.progressActive,
        inactiveTrackColor: p.progressTrack,
        thumbColor: p.progressActive,
        overlayColor: p.progressActive.withValues(alpha: 0.14),
      ),
      listTileTheme: ListTileThemeData(iconColor: p.icon),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1),
    );
  }
}