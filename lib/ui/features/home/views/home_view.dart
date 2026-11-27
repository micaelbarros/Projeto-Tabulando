import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/education_track.dart';
import '../../../../domain/models/student_progress.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';

/// Main Tabulando home screen featuring the Duck mascot, curriculum tracks,
/// Mixed Challenge banner, and interactive 1..10 multiplication tables grid.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  void _showUpcomingTrackModal(BuildContext context, EducationTrack track) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: TabulandoColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(
              color: TabulandoColors.cardOutline,
              width: 2.5,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const DuckMascot(mood: DuckMood.thinking, size: 84),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: TabulandoColors.softViolet,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'EM BREVE NO TABULANDO',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: TabulandoColors.violet,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    track.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    track.subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: TabulandoColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: track.upcomingTopics
                        .map(
                          (String topic) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: TabulandoColors.canvas,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: TabulandoColors.cardOutline,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              topic,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: TabulandoColors.ink,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  TactileButton(
                    label: 'Continuar na Tabuada!',
                    expanded: true,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progressRepository,
      builder: (BuildContext context, _) {
        final StudentProgress progress = progressRepository.progress;
        final int mastered = progress.masteredTablesCount;
        final String name = progress.studentName;

        final String greeting = mastered == 0
            ? 'Quack, $name! Qual tabuada vamos dominar hoje?'
            : mastered >= 10
                ? 'Uau, $name! Você dominou todas as 10 tabuadas! Que tal a Corrida Mista?'
                : 'Quack, $name! Você já dominou $mastered de 10 tabuadas. Bora continuar!';

        final DuckMood mood =
            mastered >= 3 ? DuckMood.celebrating : DuckMood.happy;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _TopStatusBar(progress: progress),
                          const SizedBox(height: 16),
                          DuckSpeechCard(
                            message: greeting,
                            subtitle:
                                'Escolha um número abaixo para aprender brincando ou testar sua velocidade!',
                            mood: mood,
                            customization: progress.duckStyle,
                          ),
                          const SizedBox(height: 18),
                          _TrackSelectorRow(
                            onLockedTap: (EducationTrack track) =>
                                _showUpcomingTrackModal(context, track),
                          ),
                          const SizedBox(height: 18),
                          _MixedChallengeBanner(
                            bestStars: progress.mixedBestStars,
                            bestScore: progress.mixedBestScore,
                            onPlay: () => context.push('/quiz'),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Escolha sua Tabuada',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: TabulandoColors.ink,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Toque para ver a tabuada e fazer o desafio com tempo',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: TabulandoColors.mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: TabulandoColors.softMint,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: TabulandoColors.meadowGreen
                                        .withValues(alpha: 0.4),
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  '$mastered/10',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: TabulandoColors.meadowGreenRim,
                                    fontFeatures:
                                        TabulandoTheme.tabularFigures,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 230,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        mainAxisExtent: 176,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (BuildContext context, int index) {
                          final int tableNumber = index + 1;
                          final TableProgress tp =
                              progress.progressForTable(tableNumber);
                          return _TableTileCard(
                            tableNumber: tableNumber,
                            tableProgress: tp,
                            onTap: () => context.push('/tabuada/$tableNumber'),
                          );
                        },
                        childCount: 10,
                      ),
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

class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar({required this.progress});

  final StudentProgress progress;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < 760;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (compact)
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Tabulando',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: TabulandoColors.meadowGreen,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            StatChip(
              icon: Icons.local_fire_department_rounded,
              label:
                  '${progress.streakDays} ${progress.streakDays == 1 ? 'dia' : 'dias'}',
              accentColor: TabulandoColors.tangerine,
              backgroundColor: TabulandoColors.softOrange,
              borderColor: const Color(0xFFFFD8A8),
            ),
            StatChip(
              icon: Icons.bolt_rounded,
              label: '${progress.totalXp} XP',
              accentColor: TabulandoColors.duckYellowRim,
              backgroundColor: TabulandoColors.softYellow,
              borderColor: const Color(0xFFFFE082),
            ),
            StatChip(
              icon: Icons.star_rounded,
              label: '${progress.totalStars}/${progress.maxTableStars}',
              accentColor: TabulandoColors.skyBlue,
              backgroundColor: TabulandoColors.softIce,
              borderColor: const Color(0xFFBAE6FD),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrackSelectorRow extends StatelessWidget {
  const _TrackSelectorRow({required this.onLockedTap});

  final void Function(EducationTrack track) onLockedTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: EducationTrack.catalog.map((EducationTrack track) {
          final bool active = track.isUnlocked;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TactileSurface(
              onTap: active ? null : () => onLockedTap(track),
              backgroundColor:
                  active ? TabulandoColors.meadowGreen : TabulandoColors.surface,
              borderColor: active
                  ? TabulandoColors.meadowGreenRim
                  : TabulandoColors.cardOutline,
              rimColor: active
                  ? TabulandoColors.meadowGreenRim
                  : TabulandoColors.cardRim,
              borderRadius: 16,
              rimHeight: 3,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    active ? Icons.check_circle_rounded : Icons.lock_rounded,
                    size: 18,
                    color: active ? Colors.white : TabulandoColors.mutedInk,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    track.title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: active ? Colors.white : TabulandoColors.ink,
                    ),
                  ),
                  if (!active) ...<Widget>[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: TabulandoColors.softViolet,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        track.badgeText,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: TabulandoColors.violet,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MixedChallengeBanner extends StatelessWidget {
  const _MixedChallengeBanner({
    required this.bestStars,
    required this.bestScore,
    required this.onPlay,
  });

  final int bestStars;
  final int bestScore;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF7C3AED), Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: TabulandoColors.violetRim, width: 2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: TabulandoColors.violetRim,
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 520;
          final Widget info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: TabulandoColors.duckYellow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '⚡ XP EXTRA ATIVO!',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: TabulandoColors.ink,
                      ),
                    ),
                  ),
                  if (bestScore > 0)
                    Text(
                      'Recorde: $bestScore pts',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white70,
                        fontFeatures: TabulandoTheme.tabularFigures,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Desafio Misto (1 ao 10)',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '10 contas aleatórias com 4 alternativas e cronômetro para turbinar seu raciocínio!',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                ),
              ),
            ],
          );

          final Widget cta = TactileButton(
            label: 'Jogar Agora',
            icon: Icons.play_arrow_rounded,
            onPressed: onPlay,
            expanded: !wide,
          );

          if (wide) {
            return Row(
              children: <Widget>[
                Expanded(child: info),
                const SizedBox(width: 18),
                cta,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              info,
              const SizedBox(height: 14),
              cta,
            ],
          );
        },
      ),
    );
  }
}

class _TableTileCard extends StatelessWidget {
  const _TableTileCard({
    required this.tableNumber,
    required this.tableProgress,
    required this.onTap,
  });

  final int tableNumber;
  final TableProgress tableProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accent = TabulandoColors.tableAccent(tableNumber);
    final Color rim = TabulandoColors.tableRim(tableNumber);
    final Color badgeText = TabulandoColors.tableForeground(tableNumber);

    final double progressValue = tableProgress.bestStars / 3.0;
    final String statusLabel = tableProgress.isMastered
        ? 'Mestre!'
        : tableProgress.attempts > 0
            ? 'Recorde: ${tableProgress.bestScore} pts'
            : 'Toque para explorar';

    return TactileSurface(
      onTap: onTap,
      semanticLabel:
          'Tabuada do $tableNumber, ${tableProgress.bestStars} de 3 estrelas',
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: rim,
                      offset: const Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Text(
                  '×$tableNumber',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: badgeText,
                    fontFeatures: TabulandoTheme.tabularFigures,
                  ),
                ),
              ),
              if (tableProgress.isMastered)
                const Icon(
                  Icons.verified_rounded,
                  color: TabulandoColors.meadowGreen,
                  size: 24,
                )
              else if (tableProgress.attempts == 0)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: TabulandoColors.softIce,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Novo',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: TabulandoColors.skyBlueRim,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            'Tabuada do $tableNumber',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: TabulandoColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          StarRating(stars: tableProgress.bestStars, size: 20),
          const SizedBox(height: 8),
          GlossyProgressBar(
            value: progressValue,
            color: accent,
            height: 9,
          ),
          const SizedBox(height: 6),
          Text(
            statusLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: TabulandoColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}
