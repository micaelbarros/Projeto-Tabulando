import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/achievement.dart';
import '../../../../domain/models/math_question.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../../domain/models/quiz_result.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';
import '../view_models/quiz_view_model.dart';

/// Timed gamified quiz screen with 4 multiple-choice options, countdown bar,
/// combo badges, keyboard shortcuts for PC, Duck mascot reactions, and results.
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    required this.config,
    required this.progressRepository,
    this.viewModelOverride,
  });

  final QuizConfig config;
  final ProgressRepository progressRepository;
  final QuizViewModel? viewModelOverride;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  late final QuizViewModel _viewModel;
  late final bool _ownsViewModel;
  final FocusNode _keyboardFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.viewModelOverride != null) {
      _viewModel = widget.viewModelOverride!;
      _ownsViewModel = false;
    } else {
      _viewModel = QuizViewModel(
        config: widget.config,
        progressRepository: widget.progressRepository,
      );
      _ownsViewModel = true;
    }
  }

  @override
  void dispose() {
    _keyboardFocus.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (_viewModel.isFinished) return;

    final LogicalKeyboardKey key = event.logicalKey;
    if (_viewModel.isRevealed) {
      if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.space ||
          key == LogicalKeyboardKey.numpadEnter) {
        _viewModel.nextQuestion();
      }
      return;
    }

    final List<int> options = _viewModel.currentQuestion.options;
    int? chosenIndex;
    if (key == LogicalKeyboardKey.digit1 ||
        key == LogicalKeyboardKey.numpad1 ||
        key == LogicalKeyboardKey.keyA) {
      chosenIndex = 0;
    } else if (key == LogicalKeyboardKey.digit2 ||
        key == LogicalKeyboardKey.numpad2 ||
        key == LogicalKeyboardKey.keyB) {
      chosenIndex = 1;
    } else if (key == LogicalKeyboardKey.digit3 ||
        key == LogicalKeyboardKey.numpad3 ||
        key == LogicalKeyboardKey.keyC) {
      chosenIndex = 2;
    } else if (key == LogicalKeyboardKey.digit4 ||
        key == LogicalKeyboardKey.numpad4 ||
        key == LogicalKeyboardKey.keyD) {
      chosenIndex = 3;
    }

    if (chosenIndex != null && chosenIndex < options.length) {
      _viewModel.selectAnswer(options[chosenIndex]);
    }
  }

  void _exitQuiz() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/trilha');
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _keyboardFocus,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (BuildContext context, _) {
              if (_viewModel.isFinished) {
                return _QuizResultSection(
                  result: _viewModel.finishedResult!,
                  onReplay: _viewModel.restart,
                  onBackHome: () => context.go('/trilha'),
                );
              }
              return _buildActiveQuiz(context);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActiveQuiz(BuildContext context) {
    final MathQuestion q = _viewModel.currentQuestion;
    final double timerRatio = _viewModel.timerFraction;
    final Color timerColor = timerRatio > 0.5
        ? TabulandoColors.meadowGreen
        : timerRatio > 0.25
            ? TabulandoColors.tangerine
            : TabulandoColors.coralRed;

    final DuckMood duckMood = !_viewModel.isRevealed
        ? DuckMood.happy
        : _viewModel.lastWasCorrect
            ? DuckMood.celebrating
            : DuckMood.thinking;

    final Color speechBg = !_viewModel.isRevealed
        ? TabulandoColors.softYellow
        : _viewModel.lastWasCorrect
            ? TabulandoColors.softMint
            : TabulandoColors.softCoral;

    final Color speechBorder = !_viewModel.isRevealed
        ? const Color(0xFFFFE082)
        : _viewModel.lastWasCorrect
            ? TabulandoColors.meadowGreen
            : TabulandoColors.coralRed;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: Column(
          children: <Widget>[
            // Top progress & score bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 16, 8),
              child: Row(
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 28),
                    tooltip: 'Sair do desafio',
                    onPressed: _exitQuiz,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GlossyProgressBar(
                      value: _viewModel.progressFraction,
                      color: TabulandoColors.meadowGreen,
                      height: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_viewModel.currentIndex + 1}/${_viewModel.totalQuestions}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.mutedInk,
                      fontFeatures: TabulandoTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),

            // Score + Combo + Timer strip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        StatChip(
                          icon: Icons.stars_rounded,
                          label: '${_viewModel.score} pts',
                          accentColor: TabulandoColors.duckYellowRim,
                          backgroundColor: TabulandoColors.softYellow,
                          borderColor: const Color(0xFFFFE082),
                        ),
                        if (_viewModel.combo >= 2)
                          StatChip(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Combo ×${_viewModel.combo}',
                            accentColor: TabulandoColors.tangerine,
                            backgroundColor: TabulandoColors.softOrange,
                            borderColor: const Color(0xFFFFD8A8),
                          ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: timerColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: timerColor, width: 2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.timer_rounded,
                            size: 18,
                            color: timerColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${_viewModel.remainingSeconds}s',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: timerColor,
                              fontFeatures: TabulandoTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlossyProgressBar(
                value: timerRatio,
                color: timerColor,
                height: 10,
                animationDuration: const Duration(milliseconds: 90),
              ),
            ),

            // Main scrollable quiz body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DuckSpeechCard(
                      mood: duckMood,
                      mascotSize: 70,
                      backgroundColor: speechBg,
                      borderColor: speechBorder,
                      message: _viewModel.mascotFeedback,
                    ),
                    const SizedBox(height: 16),

                    // Equation hero card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 26,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: TabulandoColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: TabulandoColors.cardOutline,
                          width: 2.5,
                        ),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: TabulandoColors.cardRim,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: TabulandoColors.softIce,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              q.topicTag,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: TabulandoColors.skyBlueRim,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _viewModel.isRevealed
                                ? '${q.factorA} × ${q.factorB} = ${q.correctAnswer}'
                                : q.prompt,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              color: TabulandoColors.ink,
                              letterSpacing: 1.0,
                              fontFeatures: TabulandoTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 2x2 Tactile Answer Options
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: q.options.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 82,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final int optionValue = q.options[index];
                        final String letter =
                            const <String>['A', 'B', 'C', 'D'][index];
                        return _AnswerOptionTile(
                          key: ValueKey<String>('option_$optionValue'),
                          letter: letter,
                          shortcutNumber: index + 1,
                          value: optionValue,
                          isRevealed: _viewModel.isRevealed,
                          isCorrectOption: optionValue == q.correctAnswer,
                          isSelected: _viewModel.selectedAnswer == optionValue,
                          onTap: () => _viewModel.selectAnswer(optionValue),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom action bar when answer is revealed
            if (_viewModel.isRevealed)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: _viewModel.lastWasCorrect
                      ? TabulandoColors.softMint
                      : TabulandoColors.softCoral,
                  border: Border(
                    top: BorderSide(
                      color: _viewModel.lastWasCorrect
                          ? TabulandoColors.meadowGreen
                          : TabulandoColors.coralRed,
                      width: 2.5,
                    ),
                  ),
                ),
                child: TactileButton(
                  label: _viewModel.isFinishing
                      ? 'Salvando pontuação...'
                      : _viewModel.isLastQuestion
                          ? 'Ver Resultado Final 🏆'
                          : 'Próxima Pergunta',
                  icon: _viewModel.isLastQuestion
                      ? Icons.emoji_events_rounded
                      : Icons.arrow_forward_rounded,
                  backgroundColor: _viewModel.lastWasCorrect
                      ? TabulandoColors.meadowGreen
                      : TabulandoColors.skyBlue,
                  rimColor: _viewModel.lastWasCorrect
                      ? TabulandoColors.meadowGreenRim
                      : TabulandoColors.skyBlueRim,
                  expanded: true,
                  onPressed:
                      _viewModel.isFinishing ? null : _viewModel.nextQuestion,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnswerOptionTile extends StatelessWidget {
  const _AnswerOptionTile({
    super.key,
    required this.letter,
    required this.shortcutNumber,
    required this.value,
    required this.isRevealed,
    required this.isCorrectOption,
    required this.isSelected,
    required this.onTap,
  });

  final String letter;
  final int shortcutNumber;
  final int value;
  final bool isRevealed;
  final bool isCorrectOption;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = TabulandoColors.surface;
    Color border = TabulandoColors.cardOutline;
    Color rim = TabulandoColors.cardRim;
    Color textColor = TabulandoColors.ink;
    IconData? badgeIcon;

    if (isRevealed) {
      if (isCorrectOption) {
        bg = TabulandoColors.softMint;
        border = TabulandoColors.meadowGreen;
        rim = TabulandoColors.meadowGreenRim;
        textColor = TabulandoColors.meadowGreenRim;
        badgeIcon = Icons.check_circle_rounded;
      } else if (isSelected) {
        bg = TabulandoColors.softCoral;
        border = TabulandoColors.coralRed;
        rim = TabulandoColors.coralRedRim;
        textColor = TabulandoColors.coralRedRim;
        badgeIcon = Icons.cancel_rounded;
      }
    }

    return TactileSurface(
      onTap: isRevealed ? null : onTap,
      enabled: !isRevealed,
      backgroundColor: bg,
      borderColor: border,
      rimColor: rim,
      borderRadius: 20,
      rimHeight: 4,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      semanticLabel: 'Alternativa $letter: $value',
      child: Stack(
        children: <Widget>[
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: border.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$shortcutNumber',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
            ),
          ),
          if (badgeIcon != null)
            Align(
              alignment: Alignment.topRight,
              child: Icon(badgeIcon, size: 22, color: textColor),
            ),
          Center(
            child: Text(
              '$value',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: textColor,
                fontFeatures: TabulandoTheme.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizResultSection extends StatelessWidget {
  const _QuizResultSection({
    required this.result,
    required this.onReplay,
    required this.onBackHome,
  });

  final QuizResult result;
  final VoidCallback onReplay;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final bool celebrated = result.starsEarned >= 1;
    final String headline = switch (result.starsEarned) {
      3 => 'Perfeito! Você brilhou! 👑',
      2 => 'Mandou super bem! 🎉',
      1 => 'Bom trabalho! Continue praticando!',
      _ => 'Bom treino! Quase lá!',
    };

    final String subtitle = celebrated
        ? 'O Patinho está super orgulhoso do seu desempenho em ${result.config.title}.'
        : 'Cada tentativa deixa seu cérebro mais forte. Que tal revisar e jogar de novo?';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
          children: <Widget>[
            Center(
              child: DuckMascot(
                mood: celebrated ? DuckMood.celebrating : DuckMood.thinking,
                size: 132,
                ringColor: celebrated
                    ? TabulandoColors.duckYellow
                    : TabulandoColors.skyBlue,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: StarRating(stars: result.starsEarned, size: 42),
            ),
            const SizedBox(height: 12),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: TabulandoColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: TabulandoColors.mutedInk,
              ),
            ),
            const SizedBox(height: 22),

            // Metrics Grid
            Row(
              children: <Widget>[
                Expanded(
                  child: _ResultMetricTile(
                    label: 'PONTOS',
                    value: '${result.totalScore}',
                    color: TabulandoColors.duckYellowRim,
                    bg: TabulandoColors.softYellow,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultMetricTile(
                    label: 'XP GANHO',
                    value: '+${result.xpEarned}',
                    color: TabulandoColors.meadowGreenRim,
                    bg: TabulandoColors.softMint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _ResultMetricTile(
                    label: 'ACERTOS',
                    value:
                        '${result.correctCount}/${result.totalQuestions} (${result.accuracyPercent}%)',
                    color: TabulandoColors.skyBlueRim,
                    bg: TabulandoColors.softIce,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultMetricTile(
                    label: 'MAIOR COMBO',
                    value: '×${result.maxCombo}',
                    color: TabulandoColors.tangerineRim,
                    bg: TabulandoColors.softOrange,
                  ),
                ),
              ],
            ),

            if (result.newlyUnlockedAchievements.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TabulandoColors.softViolet,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TabulandoColors.violet.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      '🏆 Nova medalha desbloqueada!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: TabulandoColors.violet,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...result.newlyUnlockedAchievements.map(
                      (Achievement item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: <Widget>[
                            Text(
                              item.emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${item.title} — ${item.description}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: TabulandoColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (result.missedAnswers.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TabulandoColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TabulandoColors.cardOutline,
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Vamos revisar rapidinho:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: TabulandoColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...result.missedAnswers.map((AnsweredQuestion missed) {
                      final String yours = missed.timedOut
                          ? 'tempo esgotado'
                          : 'você marcou ${missed.selectedAnswer}';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.lightbulb_rounded,
                              size: 20,
                              color: TabulandoColors.tangerine,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${missed.question.explanationText}  ($yours)',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: TabulandoColors.ink,
                                  fontFeatures: TabulandoTheme.tabularFigures,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            TactileButton(
              label: 'Jogar Novamente',
              icon: Icons.replay_rounded,
              expanded: true,
              onPressed: onReplay,
            ),
            const SizedBox(height: 12),
            TactileButton.secondary(
              label: 'Voltar para a Trilha',
              icon: Icons.home_rounded,
              expanded: true,
              onPressed: onBackHome,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultMetricTile extends StatelessWidget {
  const _ResultMetricTile({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  final String label;
  final String value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: TabulandoColors.ink,
              fontFeatures: TabulandoTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
