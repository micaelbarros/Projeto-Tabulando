import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/student_progress.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/tactile_button.dart';

/// Friends & Classroom Social tab ("Em breve" teaser with upcoming roadmap).
class FriendsView extends StatelessWidget {
  const FriendsView({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  static const List<_UpcomingSocialFeature> _upcoming =
      <_UpcomingSocialFeature>[
    _UpcomingSocialFeature(
      emoji: '🏆',
      title: 'Ranking da Turma',
      description:
          'Compare XP e estrelas com seus colegas de sala de forma saudável e divertida.',
      accent: TabulandoColors.duckYellowRim,
      bg: TabulandoColors.softYellow,
    ),
    _UpcomingSocialFeature(
      emoji: '⚔️',
      title: 'Duelo de Tabuada (1v1)',
      description:
          'Desafie um amigo no Modo Corrida em tempo real para ver quem resolve mais rápido!',
      accent: TabulandoColors.violet,
      bg: TabulandoColors.softViolet,
    ),
    _UpcomingSocialFeature(
      emoji: '🏫',
      title: 'Código da Turma',
      description:
          'Entre na sala do seu professor para receber missões semanais e novos desafios.',
      accent: TabulandoColors.skyBlueRim,
      bg: TabulandoColors.softIce,
    ),
    _UpcomingSocialFeature(
      emoji: '💛',
      title: 'Mandar "Quack!" de Incentivo',
      description:
          'Comemore as medalhas e sequências de acertos dos seus amigos com um clique.',
      accent: TabulandoColors.meadowGreenRim,
      bg: TabulandoColors.softMint,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progressRepository,
      builder: (BuildContext context, _) {
        final StudentProgress progress = progressRepository.progress;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: <Widget>[
                  const Text(
                    'Amigos e Turma',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Coming Soon Hero Banner
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF7C3AED), Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: TabulandoColors.violetRim,
                        width: 2.5,
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: TabulandoColors.violetRim,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: <Widget>[
                        DuckMascot(
                          mood: DuckMood.thinking,
                          size: 112,
                          customization: progress.duckStyle,
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: TabulandoColors.duckYellow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '🚀 EM BREVE NO TABULANDO',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: TabulandoColors.ink,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'A área de Amigos está chegando!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Por enquanto o Tabulando funciona 100% offline sem login. Na próxima fase, ${progress.studentName} vai poder adicionar colegas, entrar na turma e duelar na tabuada!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            TactileButton(
                              label: 'Treinar no Modo Corrida',
                              icon: Icons.bolt_rounded,
                              onPressed: () => context.go('/desafio'),
                            ),
                            TactileButton.secondary(
                              label: 'Personalizar Patinho',
                              icon: Icons.checkroom_rounded,
                              onPressed: () => context.go('/perfil'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  const Text(
                    'O que vem por aí',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _upcoming.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 420,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 124,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final _UpcomingSocialFeature feat = _upcoming[index];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: TabulandoColors.surface,
                          borderRadius: BorderRadius.circular(20),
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
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 54,
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: feat.bg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                feat.emoji,
                                style: const TextStyle(fontSize: 26),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    feat.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: TabulandoColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    feat.description,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: TabulandoColors.mutedInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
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

class _UpcomingSocialFeature {
  const _UpcomingSocialFeature({
    required this.emoji,
    required this.title,
    required this.description,
    required this.accent,
    required this.bg,
  });

  final String emoji;
  final String title;
  final String description;
  final Color accent;
  final Color bg;
}
