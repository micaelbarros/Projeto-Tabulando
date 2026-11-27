import 'dart:ui';

import 'package:flutter/material.dart';

/// Color tokens synthesized from the Tabulando Stitch Design System (DESIGN.md).
abstract final class TabulandoColors {
  static const Color canvas = Color(0xFFFFFDF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF2B3445);
  static const Color mutedInk = Color(0xFF64748B);

  static const Color cardOutline = Color(0xFFE5E9F0);
  static const Color cardRim = Color(0xFFD5DCE6);

  static const Color meadowGreen = Color(0xFF58CC02);
  static const Color meadowGreenRim = Color(0xFF46A302);
  static const Color softMint = Color(0xFFF2FCE8);

  static const Color duckYellow = Color(0xFFFFD43B);
  static const Color duckYellowRim = Color(0xFFE0B400);
  static const Color softYellow = Color(0xFFFFF9E0);

  static const Color skyBlue = Color(0xFF1CB0F6);
  static const Color skyBlueRim = Color(0xFF1899D6);
  static const Color softIce = Color(0xFFE8F7FE);

  static const Color tangerine = Color(0xFFFF9600);
  static const Color tangerineRim = Color(0xFFE08200);
  static const Color softOrange = Color(0xFFFFF4E5);

  static const Color violet = Color(0xFF7C3AED);
  static const Color violetRim = Color(0xFF5B21B6);
  static const Color softViolet = Color(0xFFF3E8FF);

  static const Color coralRed = Color(0xFFFF4B4B);
  static const Color coralRedRim = Color(0xFFD93636);
  static const Color softCoral = Color(0xFFFFF0F0);

  static const Color teal = Color(0xFF14B8A6);
  static const Color tealRim = Color(0xFF0F766E);

  static const Color pink = Color(0xFFEC4899);
  static const Color pinkRim = Color(0xFFBE185D);

  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoRim = Color(0xFF3730A3);

  static Color tableAccent(int tableNumber) {
    const List<Color> palette = <Color>[
      skyBlue,
      meadowGreen,
      duckYellow,
      tangerine,
      coralRed,
      violet,
      teal,
      pink,
      indigo,
      meadowGreen,
    ];
    return palette[(tableNumber - 1).clamp(0, palette.length - 1)];
  }

  static Color tableRim(int tableNumber) {
    const List<Color> palette = <Color>[
      skyBlueRim,
      meadowGreenRim,
      duckYellowRim,
      tangerineRim,
      coralRedRim,
      violetRim,
      tealRim,
      pinkRim,
      indigoRim,
      meadowGreenRim,
    ];
    return palette[(tableNumber - 1).clamp(0, palette.length - 1)];
  }

  static Color tableForeground(int tableNumber) {
    return tableNumber == 3 ? ink : Colors.white;
  }
}

/// Centralized Material 3 theme tuned for high-legibility child-friendly math play.
abstract final class TabulandoTheme {
  static const String fontFamily = 'Nunito';

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static ThemeData build() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: TabulandoColors.meadowGreen,
      primary: TabulandoColors.meadowGreen,
      secondary: TabulandoColors.duckYellow,
      tertiary: TabulandoColors.skyBlue,
      error: TabulandoColors.coralRed,
      surface: TabulandoColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: TabulandoColors.canvas,
      fontFamily: fontFamily,
      textTheme: const TextTheme(
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w900,
          color: TabulandoColors.ink,
          height: 1.15,
          fontFeatures: tabularFigures,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: TabulandoColors.ink,
          height: 1.2,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: TabulandoColors.ink,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: TabulandoColors.ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: TabulandoColors.ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: TabulandoColors.mutedInk,
        ),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: TabulandoColors.canvas,
        foregroundColor: TabulandoColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: TabulandoColors.ink,
        ),
      ),
    );
  }
}
