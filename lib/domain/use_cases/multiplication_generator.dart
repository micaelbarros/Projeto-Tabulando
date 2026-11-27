import 'dart:math';

import '../models/math_question.dart';
import '../models/quiz_config.dart';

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
        // Keep 1x1 rarer by skipping trivial 1x1 in mixed mode when pool is big.
        if (a == 1 && b == 1) continue;
        pool.add((a, b));
      }
    }
    pool.shuffle(_random);
    return pool.take(count).toList();
  }

  List<int> _buildOptions(int a, int b, int correct) {
    final Set<int> candidates = <int>{};

    // Pedagogically plausible distractors: adjacent multiples and common slips.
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

  /// Calculates gamified points earned for an answer.
  static int calculatePoints({
    required bool isCorrect,
    required int remainingSeconds,
    required int totalSeconds,
    required int nextCombo,
    required QuizConfig config,
  }) {
    if (!isCorrect) return 0;

    const int basePoints = 100;
    final double timeRatio = totalSeconds <= 0
        ? 0
        : (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
    final int speedBonus = (timeRatio * 50).round();
    final int comboBonus = min(nextCombo - 1, 5) * 15;
    final double mixedFactor = config.isMixed ? 1.5 : 1.0;

    return ((basePoints + speedBonus + comboBonus) *
            config.speed.xpMultiplier *
            mixedFactor)
        .round();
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
