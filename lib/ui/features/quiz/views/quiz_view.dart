import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/achievement.dart';
import '../../../../domain/models/duck_customization.dart';
import '../../../../domain/models/math_question.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../../domain/models/quiz_result.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';
import '../view_models/quiz_view_model.dart';

/// "Modo Corrida" timed quiz screen (and Calm Mode when timer is disabled):
/// - Instant verification on tap/key press (1-4 or A-D)
/// - Correct answer plays chime, awards speed + combo points, resets timer, and auto-advances
/// - Wrong answer turns that option red & locked while keeping the current question running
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
    if (_viewModel.isFinished || _viewModel.isAdvancing) return;

    final LogicalKeyboardKey key = event.logicalKey;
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
                  customization: widget.progressRepository.progress.duckStyle,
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
    final MathQuestion q = _viewModel.currentQuestion;
    final bool calmMode = _viewModel.isCalmMode;
    final double timerRatio = _viewModel.timerFraction;
    final Color timerColor = timerRatio > 0.5
        ? TabulandoColors.meadowGreen
        : timerRatio > 0.25
            ? TabulandoColors.tangerine
            : TabulandoColors.coralRed;

    final bool hasWrongTry = _viewModel.wrongSelectedOptions.isNotEmpty;
    final DuckMood duckMood = _viewModel.isAdvancing
        ? (_viewModel.lastWasCorrect ? DuckMood.celebrating : DuckMood.thinking)
        : (hasWrongTry ? DuckMood.thinking : DuckMood.happy);

    final Color speechBg = _viewModel.isAdvancing
        ? (_viewModel.lastWasCorrect ? pal.softMint : pal.softCoral)
        : (hasWrongTry ? pal.softCoral : pal.softYellow);

    final Color speechBorder = _viewModel.isAdvancing
        ? (_viewModel.lastWasCorrect
            ? TabulandoColors.meadowGreen
            : TabulandoColors.coralRed)
        : (hasWrongTry ? TabulandoColors.coralRed : pal.yellowBorder);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: Column(
          children: <Widget>[
            // Top progress, counter, and sound toggle
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 28),
                    tooltip: 'Sair do Modo Corrida',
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
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: pal.mutedInk,
                      fontFeatures: TabulandoTheme.tabularFigures,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: Icon(
                      _viewModel.soundEnabled
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      color: _viewModel.soundEnabled
                          ? pal.skyText
                          : pal.mutedInk,
                    ),
                    tooltip: _viewModel.soundEnabled
                        ? 'Silenciar sons'
                        : 'Ativar sons',
                    onPressed: _viewModel.toggleSound,
                  ),
                ],
              ),
            ),

            // Score + Combo + Timer (or Calm Mode) strip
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
                          backgroundColor: pal.softYellow,
                          borderColor: pal.yellowBorder,
                        ),
                        if (_viewModel.combo >= 2)
                          StatChip(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Combo ×${_viewModel.combo}',
                            accentColor: TabulandoColors.tangerine,
                            backgroundColor: pal.softOrange,
                            borderColor: pal.orangeBorder,
                          ),
                      ],
                    ),
                    if (calmMode)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: pal.softMint,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: TabulandoColors.meadowGreen,
                            width: pal.borderWidth,
                          ),
                        ),
                        child: Text(
                          '🌿 Modo Calmo',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: pal.greenText,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: timerColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: timerColor,
                            width: pal.borderWidth,
                          ),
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
            if (!calmMode) ...<Widget>[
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
            ],

            // Main quiz content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DuckSpeechCard(
                      mood: duckMood,
                      mascotSize: 70,
                      customization:
                          widget.progressRepository.progress.duckStyle,
                      backgroundColor: speechBg,
                      borderColor: speechBorder,
                      message: _viewModel.mascotFeedback,
                    ),
                    const SizedBox(height: 16),

                    // Equation hero card
                    AnimatedContainer(
                      duration: pal.anim(const Duration(milliseconds: 180)),
                      padding: const EdgeInsets.symmetric(
                        vertical: 26,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color:
                            _viewModel.isAdvancing && _viewModel.lastWasCorrect
                                ? pal.softMint
                                : pal.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _viewModel.isAdvancing
                              ? (_viewModel.lastWasCorrect
                                  ? TabulandoColors.meadowGreen
                                  : TabulandoColors.coralRed)
                              : pal.cardOutline,
                          width: pal.borderWidth + 0.5,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: _viewModel.isAdvancing
                                ? (_viewModel.lastWasCorrect
                                    ? TabulandoColors.meadowGreenRim
                                    : TabulandoColors.coralRedRim)
                                : pal.cardRim,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: pal.softIce,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  calmMode
                                      ? '🌿 Modo Calmo • ${q.topicTag}'
                                      : '🏃 Modo Corrida • ${q.topicTag}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: pal.skyText,
                                  ),
                                ),
                              ),
                              if (_viewModel.isAdvancing &&
                                  _viewModel.lastWasCorrect)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: TabulandoColors.meadowGreen,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '+${_viewModel.lastPointsEarned} pts!',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      fontFeatures:
                                          TabulandoTheme.tabularFigures,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _viewModel.isAdvancing
                                ? '${q.factorA} × ${q.factorB} = ${q.correctAnswer}'
                                : q.prompt,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              color: pal.ink,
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
                        mainAxisExtent: 86,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final int optionValue = q.options[index];
                        final String letter =
                            const <String>['A', 'B', 'C', 'D'][index];
                        final bool isWrongLocked = _viewModel
                            .wrongSelectedOptions
                            .contains(optionValue);
                        final bool isCorrectHighlight = _viewModel.isAdvancing &&
                            optionValue == q.correctAnswer;

                        return _AnswerOptionTile(
                          key: ValueKey<String>('option_$optionValue'),
                          letter: letter,
                          shortcutNumber: index + 1,
                          showShortcutHint: widget.progressRepository.progress
                              .settings.showKeyboardHints,
                          value: optionValue,
                          isLocked: _viewModel.isAdvancing || isWrongLocked,
                          isWrongLocked: isWrongLocked,
                          isCorrectHighlight: isCorrectHighlight,
                          onTap: () => _viewModel.selectAnswer(optionValue),
                        );
                      },
                    ),
                  ],
                ),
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
    required this.showShortcutHint,
    required this.value,
    required this.isLocked,
    required this.isWrongLocked,
    required this.isCorrectHighlight,
    required this.onTap,
  });

  final String letter;
  final int shortcutNumber;
  final bool showShortcutHint;
  final int value;
  final bool isLocked;
  final bool isWrongLocked;
  final bool isCorrectHighlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette pal = TabulandoPalette.of(context);
    Color bg = pal.surface;
    Color border = pal.cardOutline;
    Color rim = pal.cardRim;
    Color textColor = pal.ink;
    IconData? badgeIcon;

    if (isCorrectHighlight) {
      bg = pal.softMint;
      border = TabulandoColors.meadowGreen;
      rim = TabulandoColors.meadowGreenRim;
      textColor = pal.greenText;
      badgeIcon = Icons.check_circle_rounded;
    } else if (isWrongLocked) {
      bg = TabulandoColors.coralRed;
      border = TabulandoColors.coralRedRim;
      rim = TabulandoColors.coralRedRim;
      textColor = Colors.white;
      badgeIcon = Icons.cancel_rounded;
    }

    return TactileSurface(
      onTap: isLocked ? null : onTap,
      enabled: !isLocked,
      backgroundColor: bg,
      borderColor: border,
      rimColor: rim,
      borderRadius: 20,
      rimHeight: isWrongLocked ? 2 : 4,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      semanticLabel: isWrongLocked
          ? 'Alternativa $letter: $value (errada)'
          : 'Alternativa $letter: $value',
      child: Stack(
        children: <Widget>[
          if (showShortcutHint)
            Align(
              alignment: Alignment.topLeft,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isWrongLocked
                      ? Colors.white.withValues(alpha: 0.25)
                      : border.withValues(alpha: 0.35),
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
                decoration: isWrongLocked ? TextDecoration.lineThrough : null,
                decorationColor: Colors.white70,
                decorationThickness: 2.5,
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
    required this.customization,
    required this.onReplay,
    required this.onBackHome,
  });

  final QuizResult result;
  final DuckCustomization customization;
  final VoidCallback onReplay;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette pal = TabulandoPalette.of(context);
    final bool celebrated = result.starsEarned >= 1;
    final String headline = switch (result.starsEarned) {
      3 => 'Perfeito! Você brilhou! 👑',
      2 => 'Mandou super bem! 🎉',
      1 => 'Bom trabalho! Continue praticando!',
      _ => 'Bom treino! Quase lá!',
    };

    final String subtitle = celebrated
        ? 'O Patinho está super orgulhoso da sua corrida em ${result.config.title}.'
        : 'Cada corrida deixa seu raciocínio mais rápido. Que tal revisar e jogar de novo?';

    final List<AnsweredQuestion> toReview = result.reviewAnswers;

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
                customization: customization,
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
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: pal.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: pal.mutedInk,
              ),
            ),
            const SizedBox(height: 22),

            Row(
              children: <Widget>[
                Expanded(
                  child: _ResultMetricTile(
                    label: 'PONTOS',
                    value: '${result.totalScore}',
                    color: TabulandoColors.duckYellowRim,
                    bg: pal.softYellow,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultMetricTile(
                    label: 'XP GANHO',
                    value: '+${result.xpEarned}',
                    color: pal.greenText,
                    bg: pal.softMint,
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
                    color: pal.skyText,
                    bg: pal.softIce,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResultMetricTile(
                    label: 'MAIOR COMBO',
                    value: '×${result.maxCombo}',
                    color: pal.orangeText,
                    bg: pal.softOrange,
                  ),
                ),
              ],
            ),

            if (result.newlyUnlockedAchievements.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: pal.softViolet,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TabulandoColors.violet.withValues(alpha: 0.55),
                    width: pal.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '🏆 Nova medalha desbloqueada!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: pal.violetText,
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
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: pal.ink,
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

            if (toReview.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: pal.cardOutline,
                    width: pal.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Contas para praticar mais:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: pal.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...toReview.map((AnsweredQuestion item) {
                      final String note = item.timedOut
                          ? 'tempo esgotado'
                          : '${item.wrongAttempts} ${item.wrongAttempts == 1 ? 'erro antes de acertar' : 'erros antes de acertar'}';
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
                                '${item.question.explanationText}  ($note)',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: pal.ink,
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
              label: 'Correr Novamente',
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.45),
          width: pal.borderWidth,
        ),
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
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: pal.ink,
              fontFeatures: TabulandoTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
