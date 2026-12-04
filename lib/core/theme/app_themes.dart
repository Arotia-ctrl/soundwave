import 'package:flutter/material.dart';

import 'app_palette.dart';

class AppThemes {
  AppThemes._();

  static const String defaultId = 'violet';

  static final AppPalette navyBlue = AppPalette(
    id: 'navy_blue',
    name: 'Navy Blue',
    description: 'Bleu marine, sombre et élégant',
    brightness: Brightness.dark,
    background: const Color(0xFF0A1224),
    surface: const Color(0xFF101B33),
    surfaceSecondary: const Color(0xFF1A2A4A),
    primary: const Color(0xFF4A86E8),
    accent: const Color(0xFF8DB8FF),
    textPrimary: const Color(0xFFF0F4FC),
    textSecondary: const Color(0xFF9AA8C2),
  );

  static final AppPalette violet = AppPalette(
    id: 'violet',
    name: 'Violet',
    description: 'Violet profond, moderne et immersif',
    brightness: Brightness.dark,
    background: const Color(0xFF090711),
    surface: const Color(0xFF151020),
    surfaceSecondary: const Color(0xFF241634),
    primary: const Color(0xFF9B5DE5),
    accent: const Color(0xFFC77DFF),
    textPrimary: const Color(0xFFF4F0FA),
    textSecondary: const Color(0xFFA79BB8),
  );

  static final AppPalette pureMinimal = AppPalette(
    id: 'pure_minimal',
    name: 'Pure Minimal',
    description: 'Blanc, gris clair et bleu glacier',
    brightness: Brightness.light,
    background: const Color(0xFFFAFAFA),
    surface: const Color(0xFFFFFFFF),
    surfaceSecondary: const Color(0xFFF1F2F4),
    primary: const Color(0xFF202124),
    accent: const Color(0xFF8CBFD9),
    textPrimary: const Color(0xFF202124),
    textSecondary: const Color(0xFF777B83),
    icon: const Color(0xFF5F6368), // icônes fines et discrètes
  );

  static final AppPalette softBeige = AppPalette(
    id: 'soft_beige',
    name: 'Soft Beige',
    description: 'Crème, ivoire et caramel',
    brightness: Brightness.light,
    background: const Color(0xFFF3EDE2),
    surface: const Color(0xFFFFF9F0),
    surfaceSecondary: const Color(0xFFE9DFD0),
    primary: const Color(0xFF8B6B4A),
    accent: const Color(0xFFC18C63),
    textPrimary: const Color(0xFF352D27),
    textSecondary: const Color(0xFF8B8175),
  );

  static final AppPalette cloudyPink = AppPalette(
    id: 'cloudy_pink',
    name: 'Cloudy Pink',
    description: 'Rose pastel, nuages et ambiance dreamy',
    brightness: Brightness.light,
    background: const Color(0xFFFFF0F4),
    surface: const Color(0xFFFFE2EA),
    surfaceSecondary: const Color(0xFFF9D2DE),
    primary: const Color(0xFFD982A0),
    accent: const Color(0xFFB76E91),
    textPrimary: const Color(0xFF513744),
    textSecondary: const Color(0xFFA17D8C),
  );

  static final AppPalette lavenderDream = AppPalette(
    id: 'lavender_dream',
    name: 'Lavender Dream',
    description: 'Lavande, lilas et brume',
    brightness: Brightness.light,
    background: const Color(0xFFF1EDF8),
    surface: const Color(0xFFE6DFF2),
    surfaceSecondary: const Color(0xFFDCD1EC),
    primary: const Color(0xFF9985C5),
    accent: const Color(0xFFB9A3DE),
    textPrimary: const Color(0xFF352C47),
    textSecondary: const Color(0xFF82768F),
  );

  static final AppPalette sunsetGlow = AppPalette(
    id: 'sunset_glow',
    name: 'Sunset Glow',
    description: 'Pêche, corail et tons chauds',
    brightness: Brightness.light,
    background: const Color(0xFFFFF1E8),
    surface: const Color(0xFFFFE3D5),
    surfaceSecondary: const Color(0xFFF9CBB8),
    primary: const Color(0xFFE98261),
    accent: const Color(0xFFDB6682),
    textPrimary: const Color(0xFF49302D),
    textSecondary: const Color(0xFF99736B),
  );

  static final AppPalette forestCalm = AppPalette(
    id: 'forest_calm',
    name: 'Forest Calm',
    description: 'Vert sauge et tons naturels',
    brightness: Brightness.light,
    background: const Color(0xFFEDF2EA),
    surface: const Color(0xFFF7FAF4),
    surfaceSecondary: const Color(0xFFDCE7D8),
    primary: const Color(0xFF65866A),
    accent: const Color(0xFFA5B98D),
    textPrimary: const Color(0xFF26392C),
    textSecondary: const Color(0xFF758579),
  );

  static final AppPalette rockAlternative = AppPalette(
    id: 'rock_alternative',
    name: 'Rock / Alternative',
    description: 'Noir charbon et rouge intense',
    brightness: Brightness.dark,
    background: const Color(0xFF111111),
    surface: const Color(0xFF1D1D1D),
    surfaceSecondary: const Color(0xFF292929),
    primary: const Color(0xFFC83232),
    accent: const Color(0xFFE34A3D),
    textPrimary: const Color(0xFFF4F0EA),
    textSecondary: const Color(0xFFA39B94),
  );

  static final AppPalette cyberNeon = AppPalette(
    id: 'cyber_neon',
    name: 'Cyber Neon',
    description: 'Noir profond et vert néon',
    brightness: Brightness.dark,
    background: const Color(0xFF090D0D),
    surface: const Color(0xFF141C1B),
    surfaceSecondary: const Color(0xFF202C29),
    primary: const Color(0xFF00D9A5),
    accent: const Color(0xFFB4FF5C),
    textPrimary: const Color(0xFFF0FFF9),
    textSecondary: const Color(0xFF91A9A1),
  );

  static final AppPalette midnightGold = AppPalette(
    id: 'midnight_gold',
    name: 'Midnight Gold',
    description: 'Noir et accents dorés',
    brightness: Brightness.dark,
    background: const Color(0xFF101010),
    surface: const Color(0xFF1B1B1B),
    surfaceSecondary: const Color(0xFF28251F),
    primary: const Color(0xFFC9A45C),
    accent: const Color(0xFFE4C77E),
    textPrimary: const Color(0xFFF5F0E6),
    textSecondary: const Color(0xFFA69D8E),
  );

  /// Ordre d'affichage dans la page de sélection.
  static final List<AppPalette> all = [
    navyBlue,
    violet,
    pureMinimal,
    softBeige,
    cloudyPink,
    lavenderDream,
    sunsetGlow,
    forestCalm,
    rockAlternative,
    cyberNeon,
    midnightGold,
  ];

  static bool isKnown(String? id) => all.any((t) => t.id == id);

  static AppPalette byId(String? id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return violet;
  }
}