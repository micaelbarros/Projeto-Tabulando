import 'package:flutter_test/flutter_test.dart';
import 'package:tabulando/data/repositories/progress_repository.dart';
import 'package:tabulando/data/services/local_storage_service.dart';
import 'package:tabulando/domain/models/achievement.dart';
import 'package:tabulando/domain/models/app_settings.dart';
import 'package:tabulando/domain/models/duck_customization.dart';
import 'package:tabulando/domain/models/math_question.dart';
import 'package:tabulando/domain/models/quiz_config.dart';
import 'package:tabulando/domain/models/quiz_result.dart';

AnsweredQuestion _makeAnswer({required bool isCorrect}) {
  const MathQuestion q = MathQuestion(
    id: 'q1',
    prompt: '2 × 6 = ?',
    factorA: 2,
    factorB: 6,
    correctAnswer: 12,
    options: <int>[10, 12, 14, 16],
    hintText: '2 grupos de 6',
    explanationText: '2 × 6 = 12',
    topicTag: 'Tabuada do 2',
  );
  return AnsweredQuestion(
    question: q,
    selectedAnswer: isCorrect ? 12 : 10,
    isCorrect: isCorrect,
    timedOut: false,
    remainingSeconds: 7,
    pointsEarned: isCorrect ? 150 : 0,
  );
}

void main() {
  group('ProgressRepository', () {
    test('persists stars, XP, medals, and reloads from offline storage', () async {
      final MemoryKeyValueStore store = MemoryKeyValueStore();
      final ProgressRepository repo = ProgressRepository(
        store: store,
        nowProvider: () => DateTime(2026, 11, 26, 14, 0),
      );
      await repo.load();

      const QuizConfig config = QuizConfig(
        tableNumber: 2,
        questionCount: 10,
        speed: QuizSpeed.turbo,
      );
      final List<AnsweredQuestion> perfectAnswers = List<AnsweredQuestion>.generate(
        10,
        (int _) => _makeAnswer(isCorrect: true),
      );

      final QuizResult result = await repo.recordQuizCompletion(
        config: config,
        answers: perfectAnswers,
        totalScore: 1800,
        maxCombo: 10,
      );

      expect(result.starsEarned, 3);
      expect(result.xpEarned, greaterThan(0));
      expect(
        repo.progress.unlockedAchievementIds,
        containsAll(<String>[
          Achievement.firstQuack,
          Achievement.comboMaster,
          Achievement.perfectTable,
          Achievement.speedDuck,
        ]),
      );
      expect(repo.progress.progressForTable(2).bestStars, 3);
      expect(repo.progress.streakDays, 1);

      // Reload into a fresh repository instance using the same store.
      final ProgressRepository reloaded = ProgressRepository(store: store);
      await reloaded.load();
      expect(reloaded.progress.totalXp, repo.progress.totalXp);
      expect(reloaded.progress.progressForTable(2).bestStars, 3);
      expect(reloaded.progress.totalStars, 3);
    });

    test('preserves best stars when a later attempt scores lower', () async {
      final MemoryKeyValueStore store = MemoryKeyValueStore();
      final ProgressRepository repo = ProgressRepository(store: store);
      await repo.load();

      const QuizConfig config = QuizConfig(tableNumber: 3, questionCount: 10);

      await repo.recordQuizCompletion(
        config: config,
        answers: List<AnsweredQuestion>.generate(
          10,
          (int _) => _makeAnswer(isCorrect: true),
        ),
        totalScore: 1500,
        maxCombo: 10,
      );

      await repo.recordQuizCompletion(
        config: config,
        answers: List<AnsweredQuestion>.generate(
          10,
          (int i) => _makeAnswer(isCorrect: i < 5),
        ),
        totalScore: 500,
        maxCombo: 2,
      );

      expect(repo.progress.progressForTable(3).bestStars, 3);
      expect(repo.progress.progressForTable(3).bestScore, 1500);
      expect(repo.progress.progressForTable(3).attempts, 2);
    });

    test('persists Duck customization, student name, and AppSettings offline', () async {
      final MemoryKeyValueStore store = MemoryKeyValueStore();
      final ProgressRepository repo = ProgressRepository(store: store);
      await repo.load();

      await repo.updateStudentName('  Sofia  ');
      await repo.updateDuckStyle(
        const DuckCustomization(
          hat: DuckHat.crown,
          outfit: DuckOutfit.superhero,
          accessory: DuckAccessory.sunglasses,
          backdrop: DuckBackdrop.violet,
        ),
      );
      await repo.updateSettings(
        const AppSettings(
          soundEnabled: false,
          defaultSpeed: QuizSpeed.turbo,
          questionsPerRound: 15,
          showKeyboardHints: false,
          themePreference: AppThemePreference.dark,
          textScale: AppTextScale.extraLarge,
          highContrast: true,
          reduceMotion: true,
          calmModeNoTimer: true,
        ),
      );

      final ProgressRepository reloaded = ProgressRepository(store: store);
      await reloaded.load();

      expect(reloaded.progress.studentName, 'Sofia');
      expect(reloaded.progress.duckStyle.hat, DuckHat.crown);
      expect(reloaded.progress.duckStyle.outfit, DuckOutfit.superhero);
      expect(reloaded.progress.duckStyle.accessory, DuckAccessory.sunglasses);
      expect(reloaded.progress.duckStyle.backdrop, DuckBackdrop.violet);
      expect(reloaded.progress.settings.soundEnabled, isFalse);
      expect(reloaded.progress.settings.defaultSpeed, QuizSpeed.turbo);
      expect(reloaded.progress.settings.questionsPerRound, 15);
      expect(reloaded.progress.settings.showKeyboardHints, isFalse);
      expect(reloaded.progress.settings.themePreference, AppThemePreference.dark);
      expect(reloaded.progress.settings.textScale, AppTextScale.extraLarge);
      expect(reloaded.progress.settings.highContrast, isTrue);
      expect(reloaded.progress.settings.reduceMotion, isTrue);
      expect(reloaded.progress.settings.calmModeNoTimer, isTrue);
    });
  });
}
