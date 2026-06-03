// lib/core/theme/grimmoire_theme.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta do Grimório — couro envelhecido, sépia e tinta nanquim.
class GrimmoireColors {
  GrimmoireColors._();

  // Fundos e papiros
  static const Color parchment = Color(0xFFF2E8C9);
  static const Color parchmentDark = Color(0xFFDDC99A);
  static const Color parchmentDeep = Color(0xFFC4A96A);

  // Couro e madeira velha
  static const Color leather = Color(0xFF5C3A1E);
  static const Color leatherDark = Color(0xFF3B210E);

  // Tinta nanquim
  static const Color ink = Color(0xFF1C1209);
  static const Color inkLight = Color(0xFF3D2B1F);

  // Acentos sépia
  static const Color sepia = Color(0xFF704214);
  static const Color sepiaLight = Color(0xFFA0622A);

  // Raridades
  static const Color rarityCommon = Color(0xFF7A7A6E);
  static const Color rarityUncommon = Color(0xFF3A7A3A);
  static const Color rarityRare = Color(0xFF1E4B8C);
  static const Color rarityEpic = Color(0xFF6B2E8C);
  static const Color rarityLegendary = Color(0xFF8C6010);

  // Dourado para decorações
  static const Color gold = Color(0xFFB8860B);
  static const Color goldLight = Color(0xFFDAA520);
}

/// [ThemeData] completo com estética de grimório medieval.
class GrimmoireTheme {
  GrimmoireTheme._();

  /// Fonte caligráfica para títulos (Eater — agressiva e gótica).
  static TextStyle titleFont({
    double fontSize = 24,
    Color color = GrimmoireColors.ink,
    FontWeight weight = FontWeight.normal,
  }) {
    return GoogleFonts.eater(
      fontSize: fontSize,
      color: color,
      fontWeight: weight,
      letterSpacing: 1.2,
    );
  }

  /// Fonte serifada para corpo (IM Fell English SC — estilo manuscrito antigo).
  static TextStyle bodyFont({
    double fontSize = 14,
    Color color = GrimmoireColors.inkLight,
    FontStyle style = FontStyle.normal,
    FontWeight weight = FontWeight.normal,
  }) {
    return GoogleFonts.imFellEnglishSc(
      fontSize: fontSize,
      color: color,
      fontStyle: style,
      fontWeight: weight,
    );
  }

  static ThemeData get theme {
    final base = ThemeData.light();

    return base.copyWith(
      scaffoldBackgroundColor: GrimmoireColors.parchment,
      colorScheme: const ColorScheme.light(
        primary: GrimmoireColors.leather,
        primaryContainer: GrimmoireColors.leatherDark,
        secondary: GrimmoireColors.sepia,
        secondaryContainer: GrimmoireColors.sepiaLight,
        surface: GrimmoireColors.parchment,
        onPrimary: GrimmoireColors.parchment,
        onSecondary: GrimmoireColors.parchment,
        onSurface: GrimmoireColors.ink,
        error: Color(0xFF8B1A1A),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: GrimmoireColors.leatherDark,
        foregroundColor: GrimmoireColors.parchment,
        elevation: 4,
        shadowColor: GrimmoireColors.ink.withOpacity(0.6),
        titleTextStyle: titleFont(
          fontSize: 22,
          color: GrimmoireColors.goldLight,
        ),
        iconTheme: const IconThemeData(color: GrimmoireColors.goldLight),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: GrimmoireColors.parchmentDark.withOpacity(0.85),
        elevation: 3,
        shadowColor: GrimmoireColors.ink.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: GrimmoireColors.parchmentDeep, width: 1),
        ),
      ),

      // Input / TextField
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: GrimmoireColors.parchment.withOpacity(0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: GrimmoireColors.parchmentDeep),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: GrimmoireColors.parchmentDeep),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: GrimmoireColors.gold, width: 1.5),
        ),
        hintStyle: bodyFont(color: GrimmoireColors.sepia.withOpacity(0.6)),
        labelStyle: bodyFont(color: GrimmoireColors.sepia),
      ),

      // Chips de filtro
      chipTheme: ChipThemeData(
        backgroundColor: GrimmoireColors.parchmentDark,
        selectedColor: GrimmoireColors.leather,
        labelStyle: bodyFont(fontSize: 12, color: GrimmoireColors.ink),
        secondaryLabelStyle: bodyFont(fontSize: 12, color: GrimmoireColors.parchment),
        side: const BorderSide(color: GrimmoireColors.parchmentDeep),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),

      // Drawer
      drawerTheme: const DrawerThemeData(
        backgroundColor: GrimmoireColors.parchment,
        scrimColor: Colors.black54,
      ),

      // Texto global
      textTheme: base.textTheme.copyWith(
        displayLarge: titleFont(fontSize: 32),
        displayMedium: titleFont(fontSize: 28),
        displaySmall: titleFont(fontSize: 24),
        headlineMedium: titleFont(fontSize: 20),
        headlineSmall: titleFont(fontSize: 18),
        titleLarge: titleFont(fontSize: 16),
        bodyLarge: bodyFont(fontSize: 15),
        bodyMedium: bodyFont(fontSize: 13),
        bodySmall: bodyFont(fontSize: 11),
        labelLarge: bodyFont(fontSize: 14, weight: FontWeight.w600),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: GrimmoireColors.parchmentDeep.withOpacity(0.8),
        thickness: 1,
      ),

      // Icon
      iconTheme: const IconThemeData(color: GrimmoireColors.sepia),

      // FloatingActionButton
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: GrimmoireColors.leather,
        foregroundColor: GrimmoireColors.goldLight,
        elevation: 6,
      ),
    );
  }
}
