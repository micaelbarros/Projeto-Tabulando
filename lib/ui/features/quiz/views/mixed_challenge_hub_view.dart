import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../../domain/models/student_progress.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';

/// Quick Challenge Hub tab: configure a timed quiz (Mixed 1..10 or any single
/// table) and timer speed in two taps.
class MixedChallengeHubView extends StatefulWidget {
  const MixedChallengeHubView({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  @override
  State<MixedChallengeHubView> createState() => _MixedChallengeHubViewState();
}

class _MixedChallengeHubViewState extends State<MixedChallengeHubView> {
  int? _selectedTable; // null = Mixed 1..10
  late QuizSpeed _speed;

  @override
  void initState() {
    super.initState();
    _speed = widget.progressRepository.progress.settings.defaultSpeed;
  }

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return ListenableBuilder(
      listenable: widget.progressRepository,
      builder: (BuildContext context, _) {
        final StudentProgress progress = widget.progressRepository.progress;
        final bool calmMode = progress.settings.calmModeNoTimer;
        final String selectedName = _selectedTable == null
            ? 'Desafio Misto (1 ao 10)'
            : 'Tabuada do $_selectedTable';

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: <Widget>[
                  Text(
                    calmMode ? 'Modo Calmo 🌿' : 'Modo Corrida ⚡',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: pal.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    calmMode
                        ? 'Modo Calmo (acessibilidade) ativo: sem cronômetro para você responder no seu ritmo!'
                        : 'Responda rápido em sequência para multiplicar seus pontos! Se errar, a opção fica vermelha e você continua tentando.',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: pal.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DuckSpeechCard(
                    mood: DuckMood.celebrating,
                    mascotSize: 78,
                    customization: progress.duckStyle,
                    backgroundColor: pal.softViolet,
                    borderColor: TabulandoColors.violet.withValues(alpha: 0.5),
                    message: calmMode
                        ? 'Escolha a tabuada e pratique com calma. Eu fico na torcida!'
                        : 'Escolha o modo e a velocidade do relógio. Eu fico na torcida!',
                    subtitle: progress.mixedBestScore > 0
                        ? 'Seu recorde no Misto: ${progress.mixedBestScore} pts'
                        : 'No modo Misto você ganha XP bônus!',
                    trailing: StarRating(stars: progress.mixedBestStars),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    '1. O que você quer treinar?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: pal.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      _ScopeChip(
                        label: '⚡ Todas (Misto 1–10)',
                        selected: _selectedTable == null,
                        accent: TabulandoColors.violet,
                        rim: TabulandoColors.violetRim,
                        onTap: () => setState(() => _selectedTable = null),
                      ),
                      ...List<Widget>.generate(10, (int index) {
                        final int n = index + 1;
                        return _ScopeChip(
                          label: '×$n',
                          selected: _selectedTable == n,
                          accent: TabulandoColors.tableAccent(n),
                          rim: TabulandoColors.tableRim(n),
                          textColor: TabulandoColors.tableForeground(n),
                          onTap: () => setState(() => _selectedTable = n),
                        );
                      }),
                    ],
                  ),
                  if (!calmMode) ...<Widget>[
                    const SizedBox(height: 22),
                    Text(
                      '2. Qual a velocidade do cronômetro?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: pal.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: QuizSpeed.values.map((QuizSpeed item) {
                        final bool active = item == _speed;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: item == QuizSpeed.turbo ? 0 : 10,
                            ),
                            child: TactileSurface(
                              onTap: () => setState(() => _speed = item),
                              backgroundColor:
                                  active ? pal.softYellow : pal.surface,
                              borderColor: active
                                  ? TabulandoColors.duckYellowRim
                                  : pal.cardOutline,
                              rimColor: active
                                  ? TabulandoColors.duckYellowRim
                                  : pal.cardRim,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 8,
                              ),
                              child: Column(
                                children: <Widget>[
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: pal.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.subtitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: pal.mutedInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 26),
                  TactileButton(
                    label: 'Começar $selectedName',
                    icon: Icons.play_arrow_rounded,
                    expanded: true,
                    minHeight: 60,
                    onPressed: () {
                      final String query = _selectedTable == null
                          ? 'speed=${_speed.name}'
                          : 'table=$_selectedTable&speed=${_speed.name}';
                      context.push('/quiz?$query');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.rim,
    required this.onTap,
    this.textColor = Colors.white,
  });

  final String label;
  final bool selected;
  final Color accent;
  final Color rim;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return TactileSurface(
      onTap: onTap,
      backgroundColor: selected ? accent : pal.surface,
      borderColor: selected ? rim : pal.cardOutline,
      rimColor: selected ? rim : pal.cardRim,
      borderRadius: 16,
      rimHeight: 3,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: selected ? textColor : pal.ink,
          fontFeatures: TabulandoTheme.tabularFigures,
        ),
      ),
    );
  }
}
