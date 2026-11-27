import 'dart:math';

import '../models/math_question.dart';
import '../models/quiz_config.dart';

/// Breakdown of points earned on a single correct answer in Race Mode.
class ScoreBreakdown {
  const ScoreBreakdown({
    required this.basePoints,
    required this.speedBonus,
    required this.comboBonus,
    required this.totalPoints,
  });

  static const ScoreBreakdown zero = ScoreBreakdown(
    basePoints: 0,
    speedBonus: 0,
    comboBonus: 0,
    totalPoints: 0,
  );

  final int basePoints;
  final int speedBonus;
  final int comboBonus;
  final int totalPoints;
}

/// Generates randomized multiplication questions with pedagogically sound
/// distractors (plausible nearby answers rather than random absurd numbers).
class MultiplicationGenerator {
  MultiplicationGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathQuestion> generateRound(QuizConfig config) {
    final List<(int, int)> pairs = _buildPairs(config);
    return List<MathQuestion>.generate(pairs.length, (int index) {
      final (int a, int b) = pairs[index];
      final int answer = a * b;
      final List<int> options = _buildOptions(a, b, answer);

      return MathQuestion(
        id: 'mul_${a}_${b}_$index',
        prompt: '$a × $b = ?',
        factorA: a,
        factorB: b,
        correctAnswer: answer,
        options: options,
        hintText: 'Pense em $a grupos com $b em cada grupo!',
        explanationText: '$a × $b = $answer',
        topicTag: 'Tabuada do $a',
      );
    });
  }

  List<(int, int)> _buildPairs(QuizConfig config) {
    final int count = config.questionCount;
    final int? fixedTable = config.tableNumber;

    if (fixedTable != null) {
      final List<int> multipliers = List<int>.generate(10, (int i) => i + 1)
        ..shuffle(_random);
      final List<(int, int)> result = <(int, int)>[];
      for (int i = 0; i < count; i++) {
        final int b = multipliers[i % multipliers.length];
        result.add((fixedTable, b));
      }
      return result;
    }

    // Mixed challenge across tables 1..10 without duplicate pairs.
    final List<(int, int)> pool = <(int, int)>[];
    for (int a = 1; a <= 10; a++) {
      for (int b = 1; b <= 10; b++) {
        if (a == 1 && b == 1) continue;
        pool.add((a, b));
      }
    }
    pool.shuffle(_random);
    return pool.take(count).toList();
  }

  List<int> _buildOptions(int a, int b, int correct) {
    final Set<int> candidates = <int>{};

    final List<int> rawCandidates = <int>[
      if (b > 1) a * (b - 1),
      a * (b + 1),
      if (a > 1) (a - 1) * b,
      (a + 1) * b,
      a + b,
      correct + 1,
      correct - 1,
      correct + 2,
      correct - 2,
      correct + a,
      correct - a,
      correct + b,
      correct - b,
      correct + 10,
      correct - 10,
    ];

    rawCandidates.shuffle(_random);

    for (final int value in rawCandidates) {
      if (value > 0 && value != correct && candidates.length < 3) {
        candidates.add(value);
      }
    }

    int offset = 3;
    while (candidates.length < 3) {
      final int fallback = correct + offset;
      if (fallback > 0 && fallback != correct) {
        candidates.add(fallback);
      }
      offset++;
    }

    final List<int> options = <int>[correct, ...candidates]..shuffle(_random);
    return options;
  }

  /// Calculates detailed gamified points (base + speed bonus + combo streak).
  static ScoreBreakdown calculateScoreBreakdown({
    required bool isCorrect,
    required int remainingMillis,
    required int totalMillis,
    required int nextCombo,
    required QuizConfig config,
    int wrongAttemptsOnQuestion = 0,
  }) {
    if (!isCorrect) return ScoreBreakdown.zero;

    const int basePoints = 100;
    final double timeRatio = totalMillis <= 0
        ? 0.0
        : (remainingMillis / totalMillis).clamp(0.0, 1.0);

    // Faster answers earn up to +100 raw speed bonus!
    final int rawSpeedBonus = (timeRatio * 100).round();

    // Consecutive first-try streaks earn growing combo bonuses (+25 per streak step, up to +150).
    final int rawComboBonus =
        wrongAttemptsOnQuestion == 0 ? min(max(nextCombo - 1, 0), 6) * 25 : 0;

    // Gentle penalty if the student needed extra attempts before hitting right.
    final double attemptFactor =
        wrongAttemptsOnQuestion == 0 ? 1.0 : max(0.4, 1.0 - wrongAttemptsOnQuestion * 0.25);

    final double mixedFactor = config.isMixed ? 1.5 : 1.0;
    final double multiplier = config.speed.xpMultiplier * mixedFactor * attemptFactor;

    final int scaledBase = (basePoints * multiplier).round();
    final int scaledSpeed = (rawSpeedBonus * multiplier).round();
    final int scaledCombo = (rawComboBonus * multiplier).round();

    return ScoreBreakdown(
      basePoints: scaledBase,
      speedBonus: scaledSpeed,
      comboBonus: scaledCombo,
      totalPoints: scaledBase + scaledSpeed + scaledCombo,
    );
  }

  /// Backward-compatible helper returning total points for a question.
  static int calculatePoints({
    required bool isCorrect,
    required int remainingSeconds,
    required int totalSeconds,
    required int nextCombo,
    required QuizConfig config,
    int wrongAttemptsOnQuestion = 0,
  }) {
    return calculateScoreBreakdown(
      isCorrect: isCorrect,
      remainingMillis: remainingSeconds * 1000,
      totalMillis: totalSeconds * 1000,
      nextCombo: nextCombo,
      config: config,
      wrongAttemptsOnQuestion: wrongAttemptsOnQuestion,
    ).totalPoints;
  }

  /// Converts round performance into XP granted to the student.
  static int calculateXp({
    required int totalScore,
    required int correctCount,
    required QuizConfig config,
  }) {
    final int baseXp = (totalScore / 12).round() + (correctCount * 4);
    final int bonusMixed = config.isMixed ? 25 : 0;
    return max(10, baseXp + bonusMixed);
  }
}
