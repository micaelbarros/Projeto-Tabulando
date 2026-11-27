import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/sound_service.dart';
import '../../../../domain/models/math_question.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../../domain/models/quiz_result.dart';
import '../../../../domain/use_cases/multiplication_generator.dart';

/// Manages the interactive "Modo Corrida" timed multiplication quiz:
/// - Correct answer: plays celebratory chime, awards speed + combo points,
///   briefly flashes green, resets the timer, and auto-advances to the next question.
/// - Wrong answer: plays gentle error sound, marks ONLY that option red & locked,
///   resets the combo, and stays on the current question while the clock keeps running
///   until the student picks the right answer or time runs out.
class QuizViewModel extends ChangeNotifier {
  QuizViewModel({
    required this.config,
    required ProgressRepository progressRepository,
    MultiplicationGenerator? generator,
    SoundService? soundService,
    bool enableTimer = true,
    Duration correctAdvanceDelay = const Duration(milliseconds: 420),
    Duration timeoutAdvanceDelay = const Duration(milliseconds: 1100),
  })  : _progressRepository = progressRepository,
        _generator = generator ?? MultiplicationGenerator(),
        _soundService = soundService ?? createDefaultSoundService(),
        _calmMode = progressRepository.progress.settings.calmModeNoTimer,
        _enableTimer =
            enableTimer && !progressRepository.progress.settings.calmModeNoTimer,
        _correctAdvanceDelay = correctAdvanceDelay,
        _timeoutAdvanceDelay = timeoutAdvanceDelay {
    _soundEnabled = progressRepository.progress.settings.soundEnabled;
    _questions = _generator.generateRound(config);
    _totalMillis = config.speed.secondsPerQuestion * 1000;
    _remainingMillis = _totalMillis;
    if (_enableTimer) {
      _startQuestionTimer();
    }
  }

  final QuizConfig config;
  final ProgressRepository _progressRepository;
  final MultiplicationGenerator _generator;
  final SoundService _soundService;
  final bool _calmMode;
  final bool _enableTimer;
  final Duration _correctAdvanceDelay;
  final Duration _timeoutAdvanceDelay;

  late List<MathQuestion> _questions;
  late int _totalMillis;
  late int _remainingMillis;

  Timer? _timer;
  Timer? _advanceTimer;
  bool _disposed = false;

  bool _soundEnabled = true;

  int _currentIndex = 0;
  int _score = 0;
  int _combo = 0;
  int _maxCombo = 0;

  /// Wrong answers tapped on the CURRENT question (stay red & disabled).
  final Set<int> _wrongSelectedOptions = <int>{};
  int? _lastWrongOption;

  bool _isAdvancing = false;
  bool _lastWasCorrect = false;
  bool _lastTimedOut = false;
  ScoreBreakdown _lastBreakdown = ScoreBreakdown.zero;

  final List<AnsweredQuestion> _answers = <AnsweredQuestion>[];
  QuizResult? _finishedResult;
  bool _isFinishing = false;

  List<MathQuestion> get questions => List<MathQuestion>.unmodifiable(_questions);
  int get currentIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  MathQuestion get currentQuestion => _questions[_currentIndex];

  bool get soundEnabled => _soundEnabled;
  bool get isCalmMode => _calmMode;
  int get score => _score;
  int get combo => _combo;
  int get maxCombo => _maxCombo;

  Set<int> get wrongSelectedOptions =>
      Set<int>.unmodifiable(_wrongSelectedOptions);
  int? get lastWrongOption => _lastWrongOption;

  /// True briefly between answering correctly (or timing out) and auto-advancing.
  bool get isAdvancing => _isAdvancing;
  bool get lastWasCorrect => _lastWasCorrect;
  bool get lastTimedOut => _lastTimedOut;
  int get lastPointsEarned => _lastBreakdown.totalPoints;
  ScoreBreakdown get lastBreakdown => _lastBreakdown;

  int get remainingMillis => _remainingMillis;
  int get remainingSeconds => (_remainingMillis / 1000).ceil();
  double get timerFraction =>
      _totalMillis <= 0 ? 0.0 : (_remainingMillis / _totalMillis).clamp(0.0, 1.0);

  double get progressFraction {
    if (_questions.isEmpty) return 0;
    final int completed = _isAdvancing ? _currentIndex + 1 : _currentIndex;
    return completed / _questions.length;
  }

  bool get isLastQuestion => _currentIndex >= _questions.length - 1;
  bool get isFinished => _finishedResult != null;
  bool get isFinishing => _isFinishing;
  QuizResult? get finishedResult => _finishedResult;

  String get mascotFeedback {
    if (_isAdvancing && _lastWasCorrect) {
      final List<String> tags = <String>['+${_lastBreakdown.totalPoints} pts'];
      if (_lastBreakdown.speedBonus >= 45) {
        tags.add('⚡ Super rápido!');
      }
      if (_combo >= 2) {
        tags.add('🔥 Combo ×$_combo');
      }
      return 'Boa! ${currentQuestion.explanationText} • ${tags.join(' ')}';
    }

    if (_isAdvancing && _lastTimedOut) {
      return 'O tempo acabou! A resposta era ${currentQuestion.explanationText}. Próxima!';
    }

    if (_wrongSelectedOptions.isNotEmpty) {
      return _calmMode
          ? 'Ops, $_lastWrongOption não é! Respire fundo e tente outra opção.'
          : 'Ops, $_lastWrongOption não é! Continue tentando antes do tempo acabar!';
    }

    if (_combo >= 3) {
      return 'Quack! Combo ×$_combo acertos seguidos! Mantenha o ritmo!';
    }

    if (!_calmMode && remainingSeconds <= 3) {
      return 'Corre, o relógio está acabando! Você consegue!';
    }

    return _calmMode
        ? 'Modo Calmo! Sem pressa — quanto é ${currentQuestion.factorA} × ${currentQuestion.factorB}?'
        : 'Modo Corrida! Quanto é ${currentQuestion.factorA} × ${currentQuestion.factorB}?';
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    unawaited(
      _progressRepository.updateSettings(
        _progressRepository.progress.settings.copyWith(
          soundEnabled: _soundEnabled,
        ),
      ),
    );
    notifyListeners();
  }

  void selectAnswer(int answer) {
    if (_isAdvancing || isFinished) return;
    if (_wrongSelectedOptions.contains(answer)) return;

    final bool correct = answer == currentQuestion.correctAnswer;

    if (!correct) {
      // Wrong option turns red & stays locked, combo resets, timer keeps running!
      _wrongSelectedOptions.add(answer);
      _lastWrongOption = answer;
      _combo = 0;
      if (_soundEnabled) {
        _soundService.playWrong();
      }
      notifyListeners();
      return;
    }

    // Correct answer! Play chime, award speed + combo points, flash green,
    // reset timer, and auto-advance to the next question.
    _stopTimer();

    final int wrongAttempts = _wrongSelectedOptions.length;
    final int nextCombo = wrongAttempts == 0 ? _combo + 1 : 1;
    final ScoreBreakdown breakdown =
        MultiplicationGenerator.calculateScoreBreakdown(
      isCorrect: true,
      remainingMillis: _remainingMillis,
      totalMillis: _totalMillis,
      nextCombo: nextCombo,
      config: config,
      wrongAttemptsOnQuestion: wrongAttempts,
    );

    _combo = nextCombo;
    _maxCombo = max(_maxCombo, _combo);
    _score += breakdown.totalPoints;
    _lastBreakdown = breakdown;
    _lastWasCorrect = true;
    _lastTimedOut = false;
    _isAdvancing = true;

    _answers.add(
      AnsweredQuestion(
        question: currentQuestion,
        selectedAnswer: answer,
        isCorrect: true,
        timedOut: false,
        remainingSeconds: remainingSeconds,
        pointsEarned: breakdown.totalPoints,
        wrongAttempts: wrongAttempts,
        speedBonus: breakdown.speedBonus,
        comboBonus: breakdown.comboBonus,
      ),
    );

    if (_soundEnabled) {
      _soundService.playCorrect(combo: _combo);
    }

    notifyListeners();
    _scheduleAutoAdvance(_correctAdvanceDelay);
  }

  void _scheduleAutoAdvance(Duration delay) {
    _advanceTimer?.cancel();
    if (delay <= Duration.zero) {
      unawaited(_advanceNow());
      return;
    }
    _advanceTimer = Timer(delay, () {
      unawaited(_advanceNow());
    });
  }

  Future<void> _advanceNow() async {
    if (_disposed || !_isAdvancing || _isFinishing || isFinished) return;

    if (isLastQuestion) {
      _isFinishing = true;
      notifyListeners();

      final QuizResult result = await _progressRepository.recordQuizCompletion(
        config: config,
        answers: List<AnsweredQuestion>.unmodifiable(_answers),
        totalScore: _score,
        maxCombo: _maxCombo,
      );

      if (_disposed) return;
      _finishedResult = result;
      _isFinishing = false;
      _isAdvancing = false;
      if (_soundEnabled && result.starsEarned >= 1) {
        _soundService.playVictory();
      }
      notifyListeners();
      return;
    }

    _currentIndex++;
    _wrongSelectedOptions.clear();
    _lastWrongOption = null;
    _isAdvancing = false;
    _lastWasCorrect = false;
    _lastTimedOut = false;
    _lastBreakdown = ScoreBreakdown.zero;
    _remainingMillis = _totalMillis;
    _startQuestionTimer();
    notifyListeners();
  }

  /// Exposed for tests or when simulating elapsed time deterministically.
  @visibleForTesting
  void forceTimeoutForTest() {
    if (_isAdvancing || isFinished) return;
    _remainingMillis = 0;
    _handleTimeout();
  }

  void restart() {
    _stopTimer();
    _advanceTimer?.cancel();
    _questions = _generator.generateRound(config);
    _currentIndex = 0;
    _score = 0;
    _combo = 0;
    _maxCombo = 0;
    _wrongSelectedOptions.clear();
    _lastWrongOption = null;
    _isAdvancing = false;
    _lastWasCorrect = false;
    _lastTimedOut = false;
    _lastBreakdown = ScoreBreakdown.zero;
    _answers.clear();
    _finishedResult = null;
    _isFinishing = false;
    _remainingMillis = _totalMillis;
    _startQuestionTimer();
    notifyListeners();
  }

  void _startQuestionTimer() {
    _stopTimer();
    if (!_enableTimer) return;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (Timer t) {
      if (_disposed || _isAdvancing || isFinished) {
        t.cancel();
        return;
      }
      _remainingMillis = max(0, _remainingMillis - 100);
      if (_remainingMillis <= 0) {
        _handleTimeout();
      } else {
        notifyListeners();
      }
    });
  }

  void _handleTimeout() {
    _stopTimer();
    _isAdvancing = true;
    _lastWasCorrect = false;
    _lastTimedOut = true;
    _lastBreakdown = ScoreBreakdown.zero;
    _combo = 0;

    _answers.add(
      AnsweredQuestion(
        question: currentQuestion,
        selectedAnswer: null,
        isCorrect: false,
        timedOut: true,
        remainingSeconds: 0,
        pointsEarned: 0,
        wrongAttempts: _wrongSelectedOptions.length,
      ),
    );

    if (_soundEnabled) {
      _soundService.playTimeout();
    }

    notifyListeners();
    _scheduleAutoAdvance(_timeoutAdvanceDelay);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimer();
    _advanceTimer?.cancel();
    super.dispose();
  }
}
