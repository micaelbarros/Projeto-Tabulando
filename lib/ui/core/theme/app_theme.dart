import 'package:flutter/material.dart';

/// Brand accent color tokens synthesized from the Tabulando Stitch Design System.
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

/// Adaptive surface/ink/tint palette supporting Light, Dark, and High-Contrast modes.
class TabulandoPalette extends ThemeExtension<TabulandoPalette> {
  const TabulandoPalette({
    required this.isDark,
    required this.highContrast,
    required this.reduceMotion,
    required this.canvas,
    required this.surface,
    required this.ink,
    required this.mutedInk,
    required this.cardOutline,
    required this.cardRim,
    required this.softMint,
    required this.softYellow,
    required this.softIce,
    required this.softOrange,
    required this.softViolet,
    required this.softCoral,
    required this.yellowBorder,
    required this.orangeBorder,
    required this.iceBorder,
    required this.mintBorder,
    required this.violetText,
    required this.greenText,
    required this.skyText,
    required this.orangeText,
    required this.borderWidth,
  });

  final bool isDark;
  final bool highContrast;
  final bool reduceMotion;

  final Color canvas;
  final Color surface;
  final Color ink;
  final Color mutedInk;
  final Color cardOutline;
  final Color cardRim;

  final Color softMint;
  final Color softYellow;
  final Color softIce;
  final Color softOrange;
  final Color softViolet;
  final Color softCoral;

  final Color yellowBorder;
  final Color orangeBorder;
  final Color iceBorder;
  final Color mintBorder;

  final Color violetText;
  final Color greenText;
  final Color skyText;
  final Color orangeText;

  final double borderWidth;

  Duration anim(Duration normal) => reduceMotion ? Duration.zero : normal;

  static TabulandoPalette of(BuildContext context) {
    return Theme.of(context).extension<TabulandoPalette>() ??
        TabulandoPalette.light();
  }

  factory TabulandoPalette.light({
    bool highContrast = false,
    bool reduceMotion = false,
  }) {
    if (highContrast) {
      return TabulandoPalette(
        isDark: false,
        highContrast: true,
        reduceMotion: reduceMotion,
        canvas: const Color(0xFFFFFFFF),
        surface: const Color(0xFFFFFFFF),
        ink: const Color(0xFF0F172A),
        mutedInk: const Color(0xFF334155),
        cardOutline: const Color(0xFF475569),
        cardRim: const Color(0xFF1E293B),
        softMint: const Color(0xFFE6FAD7),
        softYellow: const Color(0xFFFFF3BF),
        softIce: const Color(0xFFD8F2FE),
        softOrange: const Color(0xFFFFE8CC),
        softViolet: const Color(0xFFEDE0FF),
        softCoral: const Color(0xFFFFE0E0),
        yellowBorder: const Color(0xFFB45309),
        orangeBorder: const Color(0xFFC2410C),
        iceBorder: const Color(0xFF0369A1),
        mintBorder: const Color(0xFF15803D),
        violetText: const Color(0xFF5B21B6),
        greenText: const Color(0xFF166534),
        skyText: const Color(0xFF0369A1),
        orangeText: const Color(0xFF9A3412),
        borderWidth: 2.5,
      );
    }

    return TabulandoPalette(
      isDark: false,
      highContrast: false,
      reduceMotion: reduceMotion,
      canvas: TabulandoColors.canvas,
      surface: TabulandoColors.surface,
      ink: TabulandoColors.ink,
      mutedInk: TabulandoColors.mutedInk,
      cardOutline: TabulandoColors.cardOutline,
      cardRim: TabulandoColors.cardRim,
      softMint: TabulandoColors.softMint,
      softYellow: TabulandoColors.softYellow,
      softIce: TabulandoColors.softIce,
      softOrange: TabulandoColors.softOrange,
      softViolet: TabulandoColors.softViolet,
      softCoral: TabulandoColors.softCoral,
      yellowBorder: const Color(0xFFFFE082),
      orangeBorder: const Color(0xFFFFD8A8),
      iceBorder: const Color(0xFFBAE6FD),
      mintBorder: const Color(0xFFB7F0A5),
      violetText: TabulandoColors.violet,
      greenText: TabulandoColors.meadowGreenRim,
      skyText: TabulandoColors.skyBlueRim,
      orangeText: TabulandoColors.tangerineRim,
      borderWidth: 2.0,
    );
  }

  factory TabulandoPalette.dark({
    bool highContrast = false,
    bool reduceMotion = false,
  }) {
    if (highContrast) {
      return TabulandoPalette(
        isDark: true,
        highContrast: true,
        reduceMotion: reduceMotion,
        canvas: const Color(0xFF090D16),
        surface: const Color(0xFF131C2E),
        ink: const Color(0xFFFFFFFF),
        mutedInk: const Color(0xFFD1D9E6),
        cardOutline: const Color(0xFF94A3B8),
        cardRim: const Color(0xFF475569),
        softMint: const Color(0xFF102A1A),
        softYellow: const Color(0xFF2D240E),
        softIce: const Color(0xFF0F263A),
        softOrange: const Color(0xFF331F0E),
        softViolet: const Color(0xFF261842),
        softCoral: const Color(0xFF3A1418),
        yellowBorder: const Color(0xFFFDE047),
        orangeBorder: const Color(0xFFFDBA74),
        iceBorder: const Color(0xFF7DD3FC),
        mintBorder: const Color(0xFF86EFAC),
        violetText: const Color(0xFFD8B4FE),
        greenText: const Color(0xFF86EFAC),
        skyText: const Color(0xFF7DD3FC),
        orangeText: const Color(0xFFFDBA74),
        borderWidth: 2.5,
      );
    }

    return TabulandoPalette(
      isDark: true,
      highContrast: false,
      reduceMotion: reduceMotion,
      canvas: const Color(0xFF111827),
      surface: const Color(0xFF1E293B),
      ink: const Color(0xFFF8FAFC),
      mutedInk: const Color(0xFF94A3B8),
      cardOutline: const Color(0xFF334155),
      cardRim: const Color(0xFF0B1220),
      softMint: const Color(0xFF142B1E),
      softYellow: const Color(0xFF2B2514),
      softIce: const Color(0xFF13283A),
      softOrange: const Color(0xFF302114),
      softViolet: const Color(0xFF261C3D),
      softCoral: const Color(0xFF33181C),
      yellowBorder: const Color(0xFF85671B),
      orangeBorder: const Color(0xFF8C5318),
      iceBorder: const Color(0xFF1E5F8A),
      mintBorder: const Color(0xFF246A36),
      violetText: const Color(0xFFC4B5FD),
      greenText: const Color(0xFF7EE752),
      skyText: const Color(0xFF56CCF2),
      orangeText: const Color(0xFFFFB74D),
      borderWidth: 2.0,
    );
  }

  /// Tints a duck backdrop card cleanly in both light and dark modes.
  Color backdropSurface(Color accent, Color lightTint) {
    return isDark ? Color.alphaBlend(accent.withValues(alpha: 0.16), surface) : lightTint;
  }

  @override
  TabulandoPalette copyWith({
    bool? isDark,
    bool? highContrast,
    bool? reduceMotion,
    Color? canvas,
    Color? surface,
    Color? ink,
    Color? mutedInk,
    Color? cardOutline,
    Color? cardRim,
    Color? softMint,
    Color? softYellow,
    Color? softIce,
    Color? softOrange,
    Color? softViolet,
    Color? softCoral,
    Color? yellowBorder,
    Color? orangeBorder,
    Color? iceBorder,
    Color? mintBorder,
    Color? violetText,
    Color? greenText,
    Color? skyText,
    Color? orangeText,
    double? borderWidth,
  }) {
    return TabulandoPalette(
      isDark: isDark ?? this.isDark,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      cardOutline: cardOutline ?? this.cardOutline,
      cardRim: cardRim ?? this.cardRim,
      softMint: softMint ?? this.softMint,
      softYellow: softYellow ?? this.softYellow,
      softIce: softIce ?? this.softIce,
      softOrange: softOrange ?? this.softOrange,
      softViolet: softViolet ?? this.softViolet,
      softCoral: softCoral ?? this.softCoral,
      yellowBorder: yellowBorder ?? this.yellowBorder,
      orangeBorder: orangeBorder ?? this.orangeBorder,
      iceBorder: iceBorder ?? this.iceBorder,
      mintBorder: mintBorder ?? this.mintBorder,
      violetText: violetText ?? this.violetText,
      greenText: greenText ?? this.greenText,
      skyText: skyText ?? this.skyText,
      orangeText: orangeText ?? this.orangeText,
      borderWidth: borderWidth ?? this.borderWidth,
    );
  }

  @override
  TabulandoPalette lerp(ThemeExtension<TabulandoPalette>? other, double t) {
    if (other is! TabulandoPalette) return this;
    return TabulandoPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      highContrast: t < 0.5 ? highContrast : other.highContrast,
      reduceMotion: t < 0.5 ? reduceMotion : other.reduceMotion,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      cardOutline: Color.lerp(cardOutline, other.cardOutline, t)!,
      cardRim: Color.lerp(cardRim, other.cardRim, t)!,
      softMint: Color.lerp(softMint, other.softMint, t)!,
      softYellow: Color.lerp(softYellow, other.softYellow, t)!,
      softIce: Color.lerp(softIce, other.softIce, t)!,
      softOrange: Color.lerp(softOrange, other.softOrange, t)!,
      softViolet: Color.lerp(softViolet, other.softViolet, t)!,
      softCoral: Color.lerp(softCoral, other.softCoral, t)!,
      yellowBorder: Color.lerp(yellowBorder, other.yellowBorder, t)!,
      orangeBorder: Color.lerp(orangeBorder, other.orangeBorder, t)!,
      iceBorder: Color.lerp(iceBorder, other.iceBorder, t)!,
      mintBorder: Color.lerp(mintBorder, other.mintBorder, t)!,
      violetText: Color.lerp(violetText, other.violetText, t)!,
      greenText: Color.lerp(greenText, other.greenText, t)!,
      skyText: Color.lerp(skyText, other.skyText, t)!,
      orangeText: Color.lerp(orangeText, other.orangeText, t)!,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
    );
  }
}

/// Centralized Material 3 themes tuned for high-legibility child-friendly math play.
abstract final class TabulandoTheme {
  static const String fontFamily = 'Nunito';

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static ThemeData build({
    bool isDark = false,
    bool highContrast = false,
    bool reduceMotion = false,
  }) {
    final TabulandoPalette palette = isDark
        ? TabulandoPalette.dark(
            highContrast: highContrast,
            reduceMotion: reduceMotion,
          )
        : TabulandoPalette.light(
            highContrast: highContrast,
            reduceMotion: reduceMotion,
          );

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: TabulandoColors.meadowGreen,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: TabulandoColors.meadowGreen,
      secondary: TabulandoColors.duckYellow,
      tertiary: TabulandoColors.skyBlue,
      error: TabulandoColors.coralRed,
      surface: palette.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      fontFamily: fontFamily,
      extensions: <ThemeExtension<dynamic>>[palette],
      dividerColor: palette.cardOutline,
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: palette.ink,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: palette.mutedInk,
        ),
      ),
      textTheme: TextTheme(
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w900,
          color: palette.ink,
          height: 1.15,
          fontFeatures: tabularFigures,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: palette.ink,
          height: 1.2,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: palette.ink,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: palette.ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: palette.mutedInk,
        ),
        labelLarge: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: palette.ink,
        ),
      ),
    );
  }
}
