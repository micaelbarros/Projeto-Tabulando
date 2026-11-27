import 'achievement.dart';
import 'math_question.dart';
import 'quiz_config.dart';

/// Immutable summary produced when a student finishes a race quiz round.
class QuizResult {
  const QuizResult({
    required this.config,
    required this.answers,
    required this.totalScore,
    required this.xpEarned,
    required this.correctCount,
    required this.maxCombo,
    required this.starsEarned,
    required this.newlyUnlockedAchievements,
    required this.completedAt,
  });

  final QuizConfig config;
  final List<AnsweredQuestion> answers;
  final int totalScore;
  final int xpEarned;
  final int correctCount;
  final int maxCombo;
  final int starsEarned;
  final List<Achievement> newlyUnlockedAchievements;
  final DateTime completedAt;

  int get totalQuestions => answers.length;

  int get firstTryCorrectCount =>
      answers.where((AnsweredQuestion a) => a.solvedOnFirstTry).length;

  int get totalWrongAttempts => answers.fold<int>(
        0,
        (int sum, AnsweredQuestion a) => sum + a.wrongAttempts,
      );

  double get accuracy =>
      totalQuestions == 0 ? 0 : correctCount / totalQuestions;

  int get accuracyPercent => (accuracy * 100).round();

  /// Questions where the student timed out or needed extra tries.
  List<AnsweredQuestion> get reviewAnswers => answers
      .where((AnsweredQuestion a) => !a.isCorrect || a.wrongAttempts > 0)
      .toList();

  List<AnsweredQuestion> get missedAnswers =>
      answers.where((AnsweredQuestion a) => !a.isCorrect).toList();

  static int calculateStars(
    int correctCount,
    int totalQuestions, {
    int totalWrongAttempts = 0,
  }) {
    if (totalQuestions <= 0) return 0;
    final double ratio = correctCount / totalQuestions;
    if (ratio >= 1.0 && totalWrongAttempts == 0) return 3;
    if (ratio >= 0.8 && totalWrongAttempts <= 2) return 2;
    if (ratio >= 0.5) return 1;
    return 0;
  }
}
