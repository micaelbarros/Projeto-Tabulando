import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabulando/data/repositories/progress_repository.dart';
import 'package:tabulando/data/services/local_storage_service.dart';
import 'package:tabulando/data/services/sound_service.dart';
import 'package:tabulando/domain/models/quiz_config.dart';
import 'package:tabulando/domain/use_cases/multiplication_generator.dart';
import 'package:tabulando/ui/features/quiz/view_models/quiz_view_model.dart';

class _RecordingSoundService implements SoundService {
  final List<String> events = <String>[];

  @override
  void playCorrect({int combo = 1}) => events.add('correct:$combo');

  @override
  void playWrong() => events.add('wrong');

  @override
  void playTimeout() => events.add('timeout');

  @override
  void playVictory() => events.add('victory');
}

void main() {
  group('QuizViewModel (Modo Corrida)', () {
    test(
      'wrong tap turns option red, resets combo, stays on question until right answer, then auto-advances and resets timer',
      () async {
        final ProgressRepository repo =
            ProgressRepository(store: MemoryKeyValueStore());
        await repo.load();
        final _RecordingSoundService sound = _RecordingSoundService();

        final QuizViewModel vm = QuizViewModel(
          config: const QuizConfig(
            tableNumber: 3,
            questionCount: 2,
            speed: QuizSpeed.normal,
          ),
          progressRepository: repo,
          generator: MultiplicationGenerator(random: Random(7)),
          soundService: sound,
          enableTimer: false,
          correctAdvanceDelay: Duration.zero,
          timeoutAdvanceDelay: Duration.zero,
        );
        addTearDown(vm.dispose);

        final int firstCorrect = vm.currentQuestion.correctAnswer;
        final int firstWrong = vm.currentQuestion.options
            .firstWhere((int opt) => opt != firstCorrect);

        // Tap a wrong option: stays on question 0, locks wrong option, plays wrong sound.
        vm.selectAnswer(firstWrong);
        expect(vm.currentIndex, 0);
        expect(vm.isAdvancing, isFalse);
        expect(vm.wrongSelectedOptions, contains(firstWrong));
        expect(vm.combo, 0);
        expect(sound.events, <String>['wrong']);

        // Tapping the same wrong option again is ignored.
        vm.selectAnswer(firstWrong);
        expect(sound.events, <String>['wrong']);

        // Now tap the correct answer: plays chime and auto-advances to question 1!
        vm.selectAnswer(firstCorrect);
        expect(sound.events, <String>['wrong', 'correct:1']);
        expect(vm.score, greaterThan(0));

        await Future<void>.delayed(Duration.zero);
        expect(vm.currentIndex, 1);
        expect(vm.wrongSelectedOptions, isEmpty);
        expect(vm.remainingSeconds, QuizSpeed.normal.secondsPerQuestion);

        // Answer question 2 cleanly on first try -> combo rises to 2 & finishes!
        final int secondCorrect = vm.currentQuestion.correctAnswer;
        vm.selectAnswer(secondCorrect);
        await Future<void>.delayed(Duration.zero);

        expect(vm.isFinished, isTrue);
        expect(vm.finishedResult!.correctCount, 2);
        expect(vm.finishedResult!.totalWrongAttempts, 1);
        expect(sound.events, contains('correct:2'));
        expect(sound.events, contains('victory'));
      },
    );

    test('timeout plays timeout sound and auto-advances to next question', () async {
      final ProgressRepository repo =
          ProgressRepository(store: MemoryKeyValueStore());
      await repo.load();
      final _RecordingSoundService sound = _RecordingSoundService();

      final QuizViewModel vm = QuizViewModel(
        config: const QuizConfig(tableNumber: 5, questionCount: 2),
        progressRepository: repo,
        generator: MultiplicationGenerator(random: Random(11)),
        soundService: sound,
        enableTimer: false,
        correctAdvanceDelay: Duration.zero,
        timeoutAdvanceDelay: Duration.zero,
      );
      addTearDown(vm.dispose);

      vm.forceTimeoutForTest();
      expect(sound.events, <String>['timeout']);
      expect(vm.combo, 0);

      await Future<void>.delayed(Duration.zero);
      expect(vm.currentIndex, 1);
      expect(vm.remainingSeconds, QuizSpeed.normal.secondsPerQuestion);
    });
  });
}
