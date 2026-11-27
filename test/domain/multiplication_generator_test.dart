import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabulando/domain/models/math_question.dart';
import 'package:tabulando/domain/models/quiz_config.dart';
import 'package:tabulando/domain/use_cases/multiplication_generator.dart';

void main() {
  group('MultiplicationGenerator', () {
    test('single table generates 10 unique multipliers with 4 distinct positive options', () {
      final MultiplicationGenerator generator =
          MultiplicationGenerator(random: Random(42));
      const QuizConfig config = QuizConfig(tableNumber: 7, questionCount: 10);

      final List<MathQuestion> questions = generator.generateRound(config);

      expect(questions, hasLength(10));

      final Set<int> multipliers = <int>{};
      for (final MathQuestion q in questions) {
        expect(q.factorA, 7);
        expect(q.factorB, inInclusiveRange(1, 10));
        expect(q.correctAnswer, q.factorA * q.factorB);
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
        expect(q.options, contains(q.correctAnswer));
        for (final int option in q.options) {
          expect(option, greaterThan(0));
        }
        multipliers.add(q.factorB);
      }
      expect(multipliers, hasLength(10));
    });

    test('mixed mode generates unique multiplication pairs across 1..10', () {
      final MultiplicationGenerator generator =
          MultiplicationGenerator(random: Random(99));
      const QuizConfig config = QuizConfig(questionCount: 10);

      final List<MathQuestion> questions = generator.generateRound(config);

      expect(questions, hasLength(10));
      final Set<String> seenPairs = <String>{};
      for (final MathQuestion q in questions) {
        expect(q.factorA, inInclusiveRange(1, 10));
        expect(q.factorB, inInclusiveRange(1, 10));
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
        expect(q.options, contains(q.correctAnswer));
        seenPairs.add('${q.factorA}x${q.factorB}');
      }
      expect(seenPairs, hasLength(10));
    });

    test('scoring awards speed, combo, and turbo/mixed bonuses', () {
      const QuizConfig normalTable = QuizConfig(
        tableNumber: 4,
        speed: QuizSpeed.normal,
      );
      const QuizConfig turboMixed = QuizConfig(
        speed: QuizSpeed.turbo,
      );

      final int wrongPoints = MultiplicationGenerator.calculatePoints(
        isCorrect: false,
        remainingSeconds: 8,
        totalSeconds: 10,
        nextCombo: 0,
        config: normalTable,
      );
      expect(wrongPoints, 0);

      final int slowPoints = MultiplicationGenerator.calculatePoints(
        isCorrect: true,
        remainingSeconds: 1,
        totalSeconds: 10,
        nextCombo: 1,
        config: normalTable,
      );
      final int fastComboPoints = MultiplicationGenerator.calculatePoints(
        isCorrect: true,
        remainingSeconds: 9,
        totalSeconds: 10,
        nextCombo: 4,
        config: normalTable,
      );
      final int turboMixedPoints = MultiplicationGenerator.calculatePoints(
        isCorrect: true,
        remainingSeconds: 5,
        totalSeconds: 6,
        nextCombo: 4,
        config: turboMixed,
      );

      expect(fastComboPoints, greaterThan(slowPoints));
      expect(turboMixedPoints, greaterThan(fastComboPoints));
    });
  });
}
