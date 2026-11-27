/// Timer pace presets for the gamified quiz mode.
enum QuizSpeed {
  relaxed(
    label: 'Tranquilo',
    secondsPerQuestion: 15,
    xpMultiplier: 1.0,
    subtitle: '15s por conta',
  ),
  normal(
    label: 'Normal',
    secondsPerQuestion: 10,
    xpMultiplier: 1.25,
    subtitle: '10s por conta',
  ),
  turbo(
    label: 'Turbo',
    secondsPerQuestion: 6,
    xpMultiplier: 1.5,
    subtitle: '6s • +50% XP',
  );

  const QuizSpeed({
    required this.label,
    required this.secondsPerQuestion,
    required this.xpMultiplier,
    required this.subtitle,
  });

  final String label;
  final int secondsPerQuestion;
  final double xpMultiplier;
  final String subtitle;

  static QuizSpeed fromName(String? value) {
    for (final speed in QuizSpeed.values) {
      if (speed.name == value) {
        return speed;
      }
    }
    return QuizSpeed.normal;
  }
}

/// Configuration for a multiplication quiz round.
class QuizConfig {
  const QuizConfig({
    this.tableNumber,
    this.questionCount = 10,
    this.speed = QuizSpeed.normal,
  });

  /// Null means Mixed Challenge (tables 1 to 10).
  final int? tableNumber;
  final int questionCount;
  final QuizSpeed speed;

  bool get isMixed => tableNumber == null;

  String get title =>
      isMixed ? 'Desafio Misto (1 ao 10)' : 'Tabuada do $tableNumber';

  String get shortLabel => isMixed ? 'Misto 1–10' : 'Tabuada do $tableNumber';

  QuizConfig copyWith({
    int? tableNumber,
    bool clearTableNumber = false,
    int? questionCount,
    QuizSpeed? speed,
  }) {
    return QuizConfig(
      tableNumber: clearTableNumber ? null : (tableNumber ?? this.tableNumber),
      questionCount: questionCount ?? this.questionCount,
      speed: speed ?? this.speed,
    );
  }
}
