import 'quiz_config.dart';

/// Persisted local preferences controlled from the Settings tab.
class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.defaultSpeed = QuizSpeed.normal,
    this.questionsPerRound = 10,
    this.showKeyboardHints = true,
  });

  final bool soundEnabled;
  final QuizSpeed defaultSpeed;
  final int questionsPerRound;
  final bool showKeyboardHints;

  static const List<int> allowedRoundLengths = <int>[5, 10, 15];

  AppSettings copyWith({
    bool? soundEnabled,
    QuizSpeed? defaultSpeed,
    int? questionsPerRound,
    bool? showKeyboardHints,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      defaultSpeed: defaultSpeed ?? this.defaultSpeed,
      questionsPerRound: questionsPerRound ?? this.questionsPerRound,
      showKeyboardHints: showKeyboardHints ?? this.showKeyboardHints,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'soundEnabled': soundEnabled,
      'defaultSpeed': defaultSpeed.name,
      'questionsPerRound': questionsPerRound,
      'showKeyboardHints': showKeyboardHints,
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
    );
  }
}
