import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/progress_repository.dart';
import '../../../domain/models/student_progress.dart';
import '../theme/app_theme.dart';
import 'duck_mascot.dart';
import 'gamified_widgets.dart';

/// Adaptive navigation shell: Duolingo-style left sidebar on PC/tablet (>=760px)
/// and tactile bottom bar on mobile (<760px).
class AdaptiveAppShell extends StatelessWidget {
  const AdaptiveAppShell({
    super.key,
    required this.navigationShell,
    required this.progressRepository,
  });

  final StatefulNavigationShell navigationShell;
  final ProgressRepository progressRepository;

  static const double desktopBreakpoint = 760;

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= desktopBreakpoint) {
          return _buildDesktopShell(context);
        }
        return _buildMobileShell(context);
      },
    );
  }

  Widget _buildDesktopShell(BuildContext context) {
    return Scaffold(
      body: Row(
        children: <Widget>[
          Container(
            width: 256,
            decoration: const BoxDecoration(
              color: TabulandoColors.surface,
              border: Border(
                right: BorderSide(
                  color: TabulandoColors.cardOutline,
                  width: 2,
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        DuckMascot(size: 48),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                              Text(
                                'Matemática Lúdica',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: TabulandoColors.mutedInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    _SidebarNavItem(
                      icon: Icons.map_rounded,
                      label: 'Trilha',
                      accentColor: TabulandoColors.meadowGreen,
                      selected: navigationShell.currentIndex == 0,
                      onTap: () => _onSelectTab(0),
                    ),
                    const SizedBox(height: 10),
                    _SidebarNavItem(
                      icon: Icons.bolt_rounded,
                      label: 'Desafio Rápido',
                      accentColor: TabulandoColors.violet,
                      selected: navigationShell.currentIndex == 1,
                      onTap: () => _onSelectTab(1),
                    ),
                    const SizedBox(height: 10),
                    _SidebarNavItem(
                      icon: Icons.emoji_events_rounded,
                      label: 'Medalhas',
                      accentColor: TabulandoColors.tangerine,
                      selected: navigationShell.currentIndex == 2,
                      onTap: () => _onSelectTab(2),
                    ),
                    const Spacer(),
                    ListenableBuilder(
                      listenable: progressRepository,
                      builder: (BuildContext context, _) {
                        final StudentProgress p = progressRepository.progress;
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: TabulandoColors.softYellow,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFFFE082),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Nível ${p.level}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: TabulandoColors.ink,
                                    ),
                                  ),
                                  Text(
                                    '${p.totalXp} XP',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: TabulandoColors.tangerineRim,
                                      fontFeatures:
                                          TabulandoTheme.tabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.rankTitle,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: TabulandoColors.mutedInk,
                                ),
                              ),
                              const SizedBox(height: 10),
                              GlossyProgressBar(
                                value: p.levelProgress,
                                height: 10,
                                color: TabulandoColors.meadowGreen,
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
          ),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  Widget _buildMobileShell(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: TabulandoColors.surface,
          border: Border(
            top: BorderSide(color: TabulandoColors.cardOutline, width: 2),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.map_rounded,
                    label: 'Trilha',
                    accentColor: TabulandoColors.meadowGreen,
                    selected: navigationShell.currentIndex == 0,
                    onTap: () => _onSelectTab(0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.bolt_rounded,
                    label: 'Desafio',
                    accentColor: TabulandoColors.violet,
                    selected: navigationShell.currentIndex == 1,
                    onTap: () => _onSelectTab(1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.emoji_events_rounded,
                    label: 'Medalhas',
                    accentColor: TabulandoColors.tangerine,
                    selected: navigationShell.currentIndex == 2,
                    onTap: () => _onSelectTab(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? accentColor.withValues(alpha: 0.55)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: 24,
              color: selected ? accentColor : TabulandoColors.mutedInk,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: selected ? accentColor : TabulandoColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? accentColor.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 24,
              color: selected ? accentColor : TabulandoColors.mutedInk,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: selected ? accentColor : TabulandoColors.mutedInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
