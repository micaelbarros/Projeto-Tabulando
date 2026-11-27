import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../../domain/models/student_progress.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';

/// Interactive "Modo Aprender" screen where students inspect tables 1..10,
/// visualize multiplication as grouped blocks, practice with flashcard hiding,
/// and launch straight into the timed quiz mode.
class LearnTableView extends StatefulWidget {
  const LearnTableView({
    super.key,
    required this.tableNumber,
    required this.progressRepository,
  });

  final int tableNumber;
  final ProgressRepository progressRepository;

  @override
  State<LearnTableView> createState() => _LearnTableViewState();
}

class _LearnTableViewState extends State<LearnTableView> {
  int _selectedMultiplier = 1;
  bool _flashcardMode = false;
  final Set<int> _revealedMultipliers = <int>{1};
  QuizSpeed _selectedSpeed = QuizSpeed.normal;

  @override
  void initState() {
    super.initState();
    _selectedSpeed = widget.progressRepository.progress.settings.defaultSpeed;
  }

  void _selectMultiplier(int multiplier) {
    setState(() {
      _selectedMultiplier = multiplier;
      if (_flashcardMode) {
        if (_revealedMultipliers.contains(multiplier)) {
          _revealedMultipliers.remove(multiplier);
        } else {
          _revealedMultipliers.add(multiplier);
        }
      }
    });
  }

  void _toggleFlashcardMode() {
    setState(() {
      _flashcardMode = !_flashcardMode;
      _revealedMultipliers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int n = widget.tableNumber.clamp(1, 10);
    final Color accent = TabulandoColors.tableAccent(n);
    final Color rim = TabulandoColors.tableRim(n);
    final Color accentFg = TabulandoColors.tableForeground(n);

    final int product = n * _selectedMultiplier;
    final bool showSelectedAnswer =
        !_flashcardMode || _revealedMultipliers.contains(_selectedMultiplier);

    final String repeatedAddition = _selectedMultiplier <= 1
        ? '$n'
        : List<String>.filled(_selectedMultiplier, '$n').join(' + ');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Voltar',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/trilha');
            }
          },
        ),
        title: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: rim, offset: const Offset(0, 2)),
                ],
              ),
              child: Text(
                '×$n',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: accentFg,
                  fontFeatures: TabulandoTheme.tabularFigures,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tabuada do $n',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _toggleFlashcardMode,
              icon: Icon(
                _flashcardMode
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                size: 18,
                color: TabulandoColors.skyBlueRim,
              ),
              label: Text(
                _flashcardMode ? 'Mostrar' : 'Flashcard',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: TabulandoColors.skyBlueRim,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.progressRepository,
        builder: (BuildContext context, _) {
          final TableProgress tp =
              widget.progressRepository.progress.progressForTable(n);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: <Widget>[
                  DuckSpeechCard(
                    mood: tp.isMastered ? DuckMood.celebrating : DuckMood.happy,
                    mascotSize: 72,
                    customization: widget.progressRepository.progress.duckStyle,
                    message: _flashcardMode
                        ? 'Modo Flashcard ativo! Tente adivinhar e toque na conta para revelar.'
                        : 'Toque em qualquer conta da tabuada do $n para ver como ela funciona!',
                    subtitle: tp.attempts > 0
                        ? 'Seu melhor resultado: ${tp.bestScore} pts • ${tp.bestStars}/3 estrelas'
                        : 'Explore a tabuada e depois encare o Modo Teste!',
                    trailing: StarRating(stars: tp.bestStars, size: 20),
                  ),
                  const SizedBox(height: 16),
                  _VisualMultiplicationCard(
                    tableNumber: n,
                    multiplier: _selectedMultiplier,
                    product: product,
                    showAnswer: showSelectedAnswer,
                    repeatedAddition: repeatedAddition,
                    accent: accent,
                    rim: rim,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Tabuada completa (1 ao 10)',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) {
                      final int crossCount = box.maxWidth >= 680 ? 5 : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 10,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 66,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          final int mult = index + 1;
                          final bool selected = mult == _selectedMultiplier;
                          final bool revealed = !_flashcardMode ||
                              _revealedMultipliers.contains(mult);
                          final int value = n * mult;

                          return TactileSurface(
                            onTap: () => _selectMultiplier(mult),
                            backgroundColor: selected
                                ? TabulandoColors.softIce
                                : TabulandoColors.surface,
                            borderColor: selected
                                ? TabulandoColors.skyBlue
                                : TabulandoColors.cardOutline,
                            rimColor: selected
                                ? TabulandoColors.skyBlueRim
                                : TabulandoColors.cardRim,
                            borderRadius: 16,
                            rimHeight: 3,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Center(
                              child: Text(
                                revealed ? '$n × $mult = $value' : '$n × $mult = ?',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: selected
                                      ? TabulandoColors.skyBlueRim
                                      : TabulandoColors.ink,
                                  fontFeatures: TabulandoTheme.tabularFigures,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: TabulandoColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: TabulandoColors.cardOutline,
                        width: 2,
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: TabulandoColors.cardRim,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Text(
                          'Pronto para o Modo Corrida?',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: TabulandoColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Acertou → som alegre, reinicia o tempo e avança! Rápido e em sequência vale muito mais pontos.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: TabulandoColors.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: QuizSpeed.values.map((QuizSpeed speed) {
                            final bool active = speed == _selectedSpeed;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: speed == QuizSpeed.turbo ? 0 : 8,
                                ),
                                child: TactileSurface(
                                  onTap: () =>
                                      setState(() => _selectedSpeed = speed),
                                  backgroundColor: active
                                      ? TabulandoColors.softYellow
                                      : TabulandoColors.canvas,
                                  borderColor: active
                                      ? TabulandoColors.duckYellowRim
                                      : TabulandoColors.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.duckYellowRim
                                      : TabulandoColors.cardRim,
                                  borderRadius: 14,
                                  rimHeight: 3,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      Text(
                                        speed.label,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: TabulandoColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        speed.subtitle,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: TabulandoColors.mutedInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        TactileButton(
                          label: 'Iniciar Modo Corrida (Tabuada do $n)',
                          icon: Icons.bolt_rounded,
                          expanded: true,
                          onPressed: () => context.push(
                            '/quiz?table=$n&speed=${_selectedSpeed.name}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VisualMultiplicationCard extends StatelessWidget {
  const _VisualMultiplicationCard({
    required this.tableNumber,
    required this.multiplier,
    required this.product,
    required this.showAnswer,
    required this.repeatedAddition,
    required this.accent,
    required this.rim,
  });

  final int tableNumber;
  final int multiplier;
  final int product;
  final bool showAnswer;
  final String repeatedAddition;
  final Color accent;
  final Color rim;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TabulandoColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 2.5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: rim.withValues(alpha: 0.35),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Text(
            showAnswer
                ? '$tableNumber × $multiplier = $product'
                : '$tableNumber × $multiplier = ?',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: TabulandoColors.ink,
              fontFeatures: TabulandoTheme.tabularFigures,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            showAnswer
                ? '$multiplier ${multiplier == 1 ? 'grupo' : 'grupos'} de $tableNumber  •  $repeatedAddition = $product'
                : 'Toque novamente na conta abaixo para revelar o resultado!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: TabulandoColors.mutedInk,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List<Widget>.generate(multiplier, (int groupIndex) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: List<Widget>.generate(tableNumber, (int _) {
                    return Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
