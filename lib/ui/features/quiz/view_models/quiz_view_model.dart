import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/math_question.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../../domain/models/quiz_result.dart';
import '../../../../domain/use_cases/multiplication_generator.dart';

/// Manages the interactive timed multiplication quiz state, combo counter,
/// countdown timer, and offline score persistence.
class QuizViewModel extends ChangeNotifier {
  QuizViewModel({
    required this.config,
    required ProgressRepository progressRepository,
    MultiplicationGenerator? generator,
    bool enableTimer = true,
  })  : _progressRepository = progressRepository,
        _generator = generator ?? MultiplicationGenerator(),
        _enableTimer = enableTimer {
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
  final bool _enableTimer;

  late List<MathQuestion> _questions;
  late int _totalMillis;
  late int _remainingMillis;

  Timer? _timer;
  bool _disposed = false;

  int _currentIndex = 0;
  int _score = 0;
  int _combo = 0;
  int _maxCombo = 0;

  int? _selectedAnswer;
  bool _isRevealed = false;
  bool _lastWasCorrect = false;
  bool _lastTimedOut = false;
  int _lastPointsEarned = 0;

  final List<AnsweredQuestion> _answers = <AnsweredQuestion>[];
  QuizResult? _finishedResult;
  bool _isFinishing = false;

  List<MathQuestion> get questions => List<MathQuestion>.unmodifiable(_questions);
  int get currentIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  MathQuestion get currentQuestion => _questions[_currentIndex];

  int get score => _score;
  int get combo => _combo;
  int get maxCombo => _maxCombo;

  int? get selectedAnswer => _selectedAnswer;
  bool get isRevealed => _isRevealed;
  bool get lastWasCorrect => _lastWasCorrect;
  bool get lastTimedOut => _lastTimedOut;
  int get lastPointsEarned => _lastPointsEarned;

  int get remainingMillis => _remainingMillis;
  int get remainingSeconds => (_remainingMillis / 1000).ceil();
  double get timerFraction =>
      _totalMillis <= 0 ? 0.0 : (_remainingMillis / _totalMillis).clamp(0.0, 1.0);

  double get progressFraction {
    if (_questions.isEmpty) return 0;
    final int completed = _isRevealed ? _currentIndex + 1 : _currentIndex;
    return completed / _questions.length;
  }

  bool get isLastQuestion => _currentIndex >= _questions.length - 1;
  bool get isFinished => _finishedResult != null;
  bool get isFinishing => _isFinishing;
  QuizResult? get finishedResult => _finishedResult;

  String get mascotFeedback {
    if (!_isRevealed) {
      if (_combo >= 3) {
        return 'Quack! Combo de $_combo acertos seguidos! Continue assim!';
      }
      if (remainingSeconds <= 3) {
        return 'Corre, o relógio está acabando! Você consegue!';
      }
      return 'Qual é o resultado de ${currentQuestion.factorA} × ${currentQuestion.factorB}?';
    }

    if (_lastWasCorrect) {
      if (_combo >= 4) {
        return 'Espetacular! +$_lastPointsEarned pts e Combo ×$_combo! 🎉';
      }
      return 'Mandou muito bem! ${currentQuestion.explanationText} (+$_lastPointsEarned pts)';
    }

    if (_lastTimedOut) {
      return 'O tempo acabou, mas sem problema! ${currentQuestion.explanationText}. Vamos pra próxima!';
    }

    return 'Quase lá! ${currentQuestion.explanationText}. ${currentQuestion.hintText}';
  }

  void selectAnswer(int answer) {
    if (_isRevealed || isFinished) return;
    _stopTimer();

    final bool correct = answer == currentQuestion.correctAnswer;
    final int nextCombo = correct ? _combo + 1 : 0;
    final int points = MultiplicationGenerator.calculatePoints(
      isCorrect: correct,
      remainingSeconds: remainingSeconds,
      totalSeconds: config.speed.secondsPerQuestion,
      nextCombo: nextCombo,
      config: config,
    );

    _selectedAnswer = answer;
    _isRevealed = true;
    _lastWasCorrect = correct;
    _lastTimedOut = false;
    _lastPointsEarned = points;
    _score += points;
    _combo = nextCombo;
    _maxCombo = max(_maxCombo, _combo);

    _answers.add(
      AnsweredQuestion(
        question: currentQuestion,
        selectedAnswer: answer,
        isCorrect: correct,
        timedOut: false,
        remainingSeconds: remainingSeconds,
        pointsEarned: points,
      ),
    );

    notifyListeners();
  }

  /// Advances to the next question or finishes the round and persists progress.
  Future<void> nextQuestion() async {
    if (!_isRevealed || _isFinishing || isFinished) return;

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
      notifyListeners();
      return;
    }

    _currentIndex++;
    _selectedAnswer = null;
    _isRevealed = false;
    _lastWasCorrect = false;
    _lastTimedOut = false;
    _lastPointsEarned = 0;
    _remainingMillis = _totalMillis;
    _startQuestionTimer();
    notifyListeners();
  }

  void restart() {
    _stopTimer();
    _questions = _generator.generateRound(config);
    _currentIndex = 0;
    _score = 0;
    _combo = 0;
    _maxCombo = 0;
    _selectedAnswer = null;
    _isRevealed = false;
    _lastWasCorrect = false;
    _lastTimedOut = false;
    _lastPointsEarned = 0;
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
      if (_disposed || _isRevealed || isFinished) {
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
    _selectedAnswer = null;
    _isRevealed = true;
    _lastWasCorrect = false;
    _lastTimedOut = true;
    _lastPointsEarned = 0;
    _combo = 0;

    _answers.add(
      AnsweredQuestion(
        question: currentQuestion,
        selectedAnswer: null,
        isCorrect: false,
        timedOut: true,
        remainingSeconds: 0,
        pointsEarned: 0,
      ),
    );
    notifyListeners();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimer();
    super.dispose();
  }
}
