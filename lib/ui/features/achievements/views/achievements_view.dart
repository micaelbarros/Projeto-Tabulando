import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/achievement.dart';
import '../../../../domain/models/student_progress.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';

/// Offline student achievements, level progression, and table mastery overview.
class AchievementsView extends StatelessWidget {
  const AchievementsView({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  Future<void> _confirmReset(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: TabulandoColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Reiniciar progresso?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: const Text(
            'Isso zera o XP, estrelas e medalhas salvos neste aparelho (útil quando outro aluno for jogar).',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: TabulandoColors.coralRed,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Zerar progresso'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await progressRepository.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progressRepository,
      builder: (BuildContext context, _) {
        final StudentProgress progress = progressRepository.progress;
        final int unlockedCount = progress.unlockedAchievementIds.length;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: <Widget>[
                  const Text(
                    'Medalhas e Progresso',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Profile Level Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: TabulandoColors.surface,
                      borderRadius: BorderRadius.circular(24),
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
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            DuckMascot(
                              mood: unlockedCount >= 2
                                  ? DuckMood.celebrating
                                  : DuckMood.happy,
                              size: 84,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: TabulandoColors.softYellow,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'NÍVEL ${progress.level}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: TabulandoColors.tangerineRim,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    progress.rankTitle,
                                    style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900,
                                      color: TabulandoColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${progress.totalXp} XP total • ${progress.xpIntoLevel}/250 para o próximo nível',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: TabulandoColors.mutedInk,
                                      fontFeatures:
                                          TabulandoTheme.tabularFigures,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  GlossyProgressBar(
                                    value: progress.levelProgress,
                                    height: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: <Widget>[
                            StatChip(
                              icon: Icons.star_rounded,
                              label:
                                  '${progress.totalStars}/${progress.maxTableStars} estrelas',
                              accentColor: TabulandoColors.duckYellowRim,
                              backgroundColor: TabulandoColors.softYellow,
                              borderColor: const Color(0xFFFFE082),
                            ),
                            StatChip(
                              icon: Icons.check_circle_rounded,
                              label:
                                  '${progress.totalCorrectAnswers} contas certas',
                              accentColor: TabulandoColors.meadowGreen,
                              backgroundColor: TabulandoColors.softMint,
                              borderColor: const Color(0xFFB7F0A5),
                            ),
                            StatChip(
                              icon: Icons.sports_esports_rounded,
                              label:
                                  '${progress.totalQuizzesCompleted} desafios feitos',
                              accentColor: TabulandoColors.skyBlue,
                              backgroundColor: TabulandoColors.softIce,
                              borderColor: const Color(0xFFBAE6FD),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  Text(
                    'Conquistas ($unlockedCount/${Achievement.catalog.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: Achievement.catalog.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 280,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 124,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final Achievement badge = Achievement.catalog[index];
                      final bool unlocked =
                          progress.unlockedAchievementIds.contains(badge.id);
                      final Color accent = Color(badge.colorValue);

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? TabulandoColors.surface
                              : TabulandoColors.canvas,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: unlocked
                                ? accent.withValues(alpha: 0.6)
                                : TabulandoColors.cardOutline,
                            width: 2,
                          ),
                          boxShadow: unlocked
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.35),
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : const <BoxShadow>[],
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? accent.withValues(alpha: 0.18)
                                    : TabulandoColors.cardOutline,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Opacity(
                                opacity: unlocked ? 1.0 : 0.4,
                                child: Text(
                                  badge.emoji,
                                  style: const TextStyle(fontSize: 26),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          badge.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            color: unlocked
                                                ? TabulandoColors.ink
                                                : TabulandoColors.mutedInk,
                                          ),
                                        ),
                                      ),
                                      if (unlocked)
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: TabulandoColors.meadowGreen,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    badge.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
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

                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TactileButton.secondary(
                      label: 'Reiniciar progresso local',
                      icon: Icons.refresh_rounded,
                      onPressed: () => _confirmReset(context),
                    ),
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
