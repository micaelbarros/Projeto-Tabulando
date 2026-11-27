/// Generic math question model designed to support multiplication today
/// and future modules (fractions, equations, trigonometry) seamlessly.
class MathQuestion {
  const MathQuestion({
    required this.id,
    required this.prompt,
    required this.factorA,
    required this.factorB,
    required this.correctAnswer,
    required this.options,
    required this.hintText,
    required this.explanationText,
    required this.topicTag,
  });

  final String id;
  final String prompt;
  final int factorA;
  final int factorB;
  final int correctAnswer;
  final List<int> options;
  final String hintText;
  final String explanationText;
  final String topicTag;
}

/// Record of a student's outcome on a single [MathQuestion] in Race Mode.
class AnsweredQuestion {
  const AnsweredQuestion({
    required this.question,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.timedOut,
    required this.remainingSeconds,
    required this.pointsEarned,
    this.wrongAttempts = 0,
    this.speedBonus = 0,
    this.comboBonus = 0,
  });

  final MathQuestion question;
  final int? selectedAnswer;
  final bool isCorrect;
  final bool timedOut;
  final int remainingSeconds;
  final int pointsEarned;
  final int wrongAttempts;
  final int speedBonus;
  final int comboBonus;

  bool get solvedOnFirstTry => isCorrect && wrongAttempts == 0;
}
