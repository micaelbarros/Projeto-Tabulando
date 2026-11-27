import 'quiz_config.dart';

/// App theme preference stored locally.
enum AppThemePreference {
  system(label: 'Sistema', emoji: '📱'),
  light(label: 'Claro', emoji: '☀️'),
  dark(label: 'Escuro', emoji: '🌙');

  const AppThemePreference({required this.label, required this.emoji});

  final String label;
  final String emoji;

  static AppThemePreference fromName(String? value) {
    for (final AppThemePreference item in AppThemePreference.values) {
      if (item.name == value) return item;
    }
    return AppThemePreference.system;
  }
}

/// Accessible text size presets applied across the app.
enum AppTextScale {
  normal(label: 'Normal', scale: 1.0),
  large(label: 'Grande', scale: 1.15),
  extraLarge(label: 'Extra', scale: 1.3);

  const AppTextScale({required this.label, required this.scale});

  final String label;
  final double scale;

  static AppTextScale fromName(String? value) {
    for (final AppTextScale item in AppTextScale.values) {
      if (item.name == value) return item;
    }
    return AppTextScale.normal;
  }
}

/// Persisted local preferences controlled from the Settings tab.
class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.defaultSpeed = QuizSpeed.normal,
    this.questionsPerRound = 10,
    this.showKeyboardHints = true,
    this.themePreference = AppThemePreference.system,
    this.textScale = AppTextScale.normal,
    this.highContrast = false,
    this.reduceMotion = false,
    this.calmModeNoTimer = false,
  });

  final bool soundEnabled;
  final QuizSpeed defaultSpeed;
  final int questionsPerRound;
  final bool showKeyboardHints;
  final AppThemePreference themePreference;
  final AppTextScale textScale;
  final bool highContrast;
  final bool reduceMotion;
  final bool calmModeNoTimer;

  static const List<int> allowedRoundLengths = <int>[5, 10, 15];

  AppSettings copyWith({
    bool? soundEnabled,
    QuizSpeed? defaultSpeed,
    int? questionsPerRound,
    bool? showKeyboardHints,
    AppThemePreference? themePreference,
    AppTextScale? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? calmModeNoTimer,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      defaultSpeed: defaultSpeed ?? this.defaultSpeed,
      questionsPerRound: questionsPerRound ?? this.questionsPerRound,
      showKeyboardHints: showKeyboardHints ?? this.showKeyboardHints,
      themePreference: themePreference ?? this.themePreference,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      calmModeNoTimer: calmModeNoTimer ?? this.calmModeNoTimer,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'soundEnabled': soundEnabled,
      'defaultSpeed': defaultSpeed.name,
      'questionsPerRound': questionsPerRound,
      'showKeyboardHints': showKeyboardHints,
      'themePreference': themePreference.name,
      'textScale': textScale.name,
      'highContrast': highContrast,
      'reduceMotion': reduceMotion,
      'calmModeNoTimer': calmModeNoTimer,
    };
  }

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final int rawCount = (json['questionsPerRound'] as num?)?.toInt() ?? 10;
    final int safeCount =
        allowedRoundLengths.contains(rawCount) ? rawCount : 10;
    return AppSettings(
      soundEnabled: (json['soundEnabled'] as bool?) ?? true,
      defaultSpeed: QuizSpeed.fromName(json['defaultSpeed'] as String?),
      questionsPerRound: safeCount,
      showKeyboardHints: (json['showKeyboardHints'] as bool?) ?? true,
      themePreference:
          AppThemePreference.fromName(json['themePreference'] as String?),
      textScale: AppTextScale.fromName(json['textScale'] as String?),
      highContrast: (json['highContrast'] as bool?) ?? false,
      reduceMotion: (json['reduceMotion'] as bool?) ?? false,
      calmModeNoTimer: (json['calmModeNoTimer'] as bool?) ?? false,
    );
  }
}
