import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/models/achievement.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/duck_customization.dart';
import '../../domain/models/math_question.dart';
import '../../domain/models/quiz_config.dart';
import '../../domain/models/quiz_result.dart';
import '../../domain/models/student_progress.dart';
import '../../domain/use_cases/multiplication_generator.dart';
import '../services/local_storage_service.dart';

/// Single source of truth for offline student progress, stars, XP, and medals.
class ProgressRepository extends ChangeNotifier {
  ProgressRepository({
    required KeyValueStore store,
    DateTime Function()? nowProvider,
  })  : _store = store,
        _now = nowProvider ?? DateTime.now;

  static const String _storageKey = 'tabulando_student_progress_v1';

  final KeyValueStore _store;
  final DateTime Function() _now;

  StudentProgress _progress = const StudentProgress();
  StudentProgress get progress => _progress;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    try {
      final String? raw = await _store.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<Object?, Object?>) {
          final Map<String, Object?> typed = <String, Object?>{};
          decoded.forEach((Object? k, Object? v) {
            if (k is String) typed[k] = v;
          });
          _progress = StudentProgress.fromJson(typed);
        }
      }
    } catch (_) {
      _progress = const StudentProgress();
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<QuizResult> recordQuizCompletion({
    required QuizConfig config,
    required List<AnsweredQuestion> answers,
    required int totalScore,
    required int maxCombo,
  }) async {
    final DateTime now = _now();
    final int correctCount =
        answers.where((AnsweredQuestion a) => a.isCorrect).length;
    final int totalWrongAttempts = answers.fold<int>(
      0,
      (int sum, AnsweredQuestion a) => sum + a.wrongAttempts,
    );
    final int starsEarned = QuizResult.calculateStars(
      correctCount,
      answers.length,
      totalWrongAttempts: totalWrongAttempts,
    );
    final int xpEarned = MultiplicationGenerator.calculateXp(
      totalScore: totalScore,
      correctCount: correctCount,
      config: config,
    );

    final String todayKey = _formatDate(now);
    final int updatedStreak = _computeNextStreak(
      previousDateKey: _progress.lastPlayedDate,
      currentStreak: _progress.streakDays,
      now: now,
    );

    final Map<int, TableProgress> updatedTables =
        Map<int, TableProgress>.from(_progress.tables);

    int mixedBestStars = _progress.mixedBestStars;
    int mixedBestScore = _progress.mixedBestScore;

    if (config.isMixed) {
      mixedBestStars = max(mixedBestStars, starsEarned);
      mixedBestScore = max(mixedBestScore, totalScore);
    } else {
      final int tableNum = config.tableNumber!;
      final TableProgress existing = _progress.progressForTable(tableNum);
      final double accuracy =
          answers.isEmpty ? 0.0 : correctCount / answers.length;
      updatedTables[tableNum] = existing.copyWith(
        bestStars: max(existing.bestStars, starsEarned),
        bestScore: max(existing.bestScore, totalScore),
        attempts: existing.attempts + 1,
        bestAccuracy: max(existing.bestAccuracy, accuracy),
      );
    }

    StudentProgress candidate = _progress.copyWith(
      totalXp: _progress.totalXp + xpEarned,
      streakDays: updatedStreak,
      lastPlayedDate: todayKey,
      totalQuizzesCompleted: _progress.totalQuizzesCompleted + 1,
      totalCorrectAnswers: _progress.totalCorrectAnswers + correctCount,
      tables: updatedTables,
      mixedBestStars: mixedBestStars,
      mixedBestScore: mixedBestScore,
    );

    final Set<String> unlocked =
        Set<String>.from(candidate.unlockedAchievementIds);
    final List<Achievement> newlyUnlocked = <Achievement>[];

    void unlockIf(String id, bool condition) {
      if (condition && unlocked.add(id)) {
        final Achievement? item = Achievement.byId(id);
        if (item != null) newlyUnlocked.add(item);
      }
    }

    final double accuracy =
        answers.isEmpty ? 0.0 : correctCount / answers.length;

    unlockIf(Achievement.firstQuack, candidate.totalQuizzesCompleted >= 1);
    unlockIf(Achievement.comboMaster, maxCombo >= 5);
    unlockIf(
      Achievement.perfectTable,
      answers.isNotEmpty && accuracy >= 1.0 && totalWrongAttempts == 0,
    );
    unlockIf(
      Achievement.speedDuck,
      config.speed == QuizSpeed.turbo && accuracy >= 0.7,
    );
    unlockIf(Achievement.mixedHero, config.isMixed && starsEarned >= 2);
    unlockIf(Achievement.starCollector, candidate.totalStars >= 15);

    candidate = candidate.copyWith(unlockedAchievementIds: unlocked);
    _progress = candidate;
    await _persist();
    notifyListeners();

    return QuizResult(
      config: config,
      answers: answers,
      totalScore: totalScore,
      xpEarned: xpEarned,
      correctCount: correctCount,
      maxCombo: maxCombo,
      starsEarned: starsEarned,
      newlyUnlockedAchievements: newlyUnlocked,
      completedAt: now,
    );
  }

  Future<void> updateDuckStyle(DuckCustomization style) async {
    _progress = _progress.copyWith(duckStyle: style);
    await _persist();
    notifyListeners();
  }

  Future<void> updateStudentName(String name) async {
    final String cleaned = name.trim();
    _progress = _progress.copyWith(
      studentName: cleaned.isEmpty ? 'Patinho' : cleaned,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _progress = _progress.copyWith(settings: settings);
    await _persist();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _progress = const StudentProgress();
    await _store.remove(_storageKey);
    notifyListeners();
  }

  Future<void> _persist() async {
    final String encoded = jsonEncode(_progress.toJson());
    await _store.setString(_storageKey, encoded);
  }

  int _computeNextStreak({
    required String? previousDateKey,
    required int currentStreak,
    required DateTime now,
  }) {
    final String today = _formatDate(now);
    if (previousDateKey == null) return 1;
    if (previousDateKey == today) return max(1, currentStreak);

    final DateTime yesterday = now.subtract(const Duration(days: 1));
    if (previousDateKey == _formatDate(yesterday)) {
      return currentStreak + 1;
    }
    return 1;
  }

  String _formatDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
