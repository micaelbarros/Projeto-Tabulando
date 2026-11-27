import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/progress_repository.dart';
import '../../../domain/models/student_progress.dart';
import '../theme/app_theme.dart';
import 'duck_mascot.dart';
import 'gamified_widgets.dart';

/// Adaptive 5-tab navigation shell:
/// - PC/tablet (>=760px): Duolingo-style left sidebar with live customized Duck
/// - Mobile (<760px): clean 5-tab bottom navigation bar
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return Scaffold(
      body: Row(
        children: <Widget>[
          Container(
            width: 256,
            decoration: BoxDecoration(
              color: pal.surface,
              border: Border(
                right: BorderSide(
                  color: pal.cardOutline,
                  width: pal.borderWidth,
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: ListenableBuilder(
                  listenable: progressRepository,
                  builder: (BuildContext context, _) {
                    final StudentProgress p = progressRepository.progress;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            DuckMascot(
                              size: 48,
                              customization: p.duckStyle,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text(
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
                                      color: pal.mutedInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _SidebarNavItem(
                          icon: Icons.map_rounded,
                          label: 'Trilha',
                          accentColor: TabulandoColors.meadowGreen,
                          selected: navigationShell.currentIndex == 0,
                          onTap: () => _onSelectTab(0),
                        ),
                        const SizedBox(height: 8),
                        _SidebarNavItem(
                          icon: Icons.bolt_rounded,
                          label: 'Modo Corrida',
                          accentColor: TabulandoColors.violet,
                          selected: navigationShell.currentIndex == 1,
                          onTap: () => _onSelectTab(1),
                        ),
                        const SizedBox(height: 8),
                        _SidebarNavItem(
                          icon: Icons.group_rounded,
                          label: 'Amigos',
                          trailingTag: 'Em breve',
                          accentColor: TabulandoColors.indigo,
                          selected: navigationShell.currentIndex == 2,
                          onTap: () => _onSelectTab(2),
                        ),
                        const SizedBox(height: 8),
                        _SidebarNavItem(
                          icon: Icons.face_retouching_natural_rounded,
                          label: 'Perfil',
                          accentColor: TabulandoColors.tangerine,
                          selected: navigationShell.currentIndex == 3,
                          onTap: () => _onSelectTab(3),
                        ),
                        const SizedBox(height: 8),
                        _SidebarNavItem(
                          icon: Icons.settings_rounded,
                          label: 'Configurações',
                          accentColor: TabulandoColors.skyBlue,
                          selected: navigationShell.currentIndex == 4,
                          onTap: () => _onSelectTab(4),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: pal.softYellow,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: pal.yellowBorder,
                              width: pal.borderWidth,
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
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: pal.ink,
                                    ),
                                  ),
                                  Text(
                                    '${p.totalXp} XP',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: pal.orangeText,
                                      fontFeatures:
                                          TabulandoTheme.tabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.rankTitle,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: pal.mutedInk,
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
                        ),
                      ],
                    );
                  },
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: pal.surface,
          border: Border(
            top: BorderSide(color: pal.cardOutline, width: pal.borderWidth),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.bolt_rounded,
                    label: 'Corrida',
                    accentColor: TabulandoColors.violet,
                    selected: navigationShell.currentIndex == 1,
                    onTap: () => _onSelectTab(1),
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.group_rounded,
                    label: 'Amigos',
                    accentColor: TabulandoColors.indigo,
                    selected: navigationShell.currentIndex == 2,
                    onTap: () => _onSelectTab(2),
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.face_retouching_natural_rounded,
                    label: 'Perfil',
                    accentColor: TabulandoColors.tangerine,
                    selected: navigationShell.currentIndex == 3,
                    onTap: () => _onSelectTab(3),
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.settings_rounded,
                    label: 'Ajustes',
                    accentColor: TabulandoColors.skyBlue,
                    selected: navigationShell.currentIndex == 4,
                    onTap: () => _onSelectTab(4),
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
    this.trailingTag,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;
  final String? trailingTag;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: pal.anim(const Duration(milliseconds: 160)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? accentColor.withValues(alpha: pal.isDark ? 0.22 : 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? accentColor.withValues(alpha: 0.7)
                  : Colors.transparent,
              width: pal.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 22,
                color: selected ? accentColor : pal.mutedInk,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: selected ? accentColor : pal.ink,
                  ),
                ),
              ),
              if (trailingTag != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: pal.softViolet,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trailingTag!,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: pal.violetText,
                    ),
                  ),
                ),
            ],
          ),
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: pal.anim(const Duration(milliseconds: 150)),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          decoration: BoxDecoration(
            color: selected
                ? accentColor.withValues(alpha: pal.isDark ? 0.22 : 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? accentColor.withValues(alpha: 0.65)
                  : Colors.transparent,
              width: pal.borderWidth,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 22,
                color: selected ? accentColor : pal.mutedInk,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: selected ? accentColor : pal.mutedInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
