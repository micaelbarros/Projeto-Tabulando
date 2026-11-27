import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Duolingo-style glossy capsule progress bar with top specular highlight.
class GlossyProgressBar extends StatelessWidget {
  const GlossyProgressBar({
    super.key,
    required this.value,
    this.color = TabulandoColors.meadowGreen,
    this.trackColor,
    this.height = 16,
    this.animationDuration = const Duration(milliseconds: 220),
  });

  final double value;
  final Color color;
  final Color? trackColor;
  final double height;
  final Duration animationDuration;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    final double clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: height,
        color: trackColor ?? p.cardOutline,
        alignment: Alignment.centerLeft,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double fillWidth = constraints.maxWidth * clamped;
            return AnimatedContainer(
              duration: p.anim(animationDuration),
              curve: Curves.easeOutCubic,
              width: fillWidth,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
              child: fillWidth > 14
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.only(
                          top: 3,
                          left: 6,
                          right: 6,
                        ),
                        height: height * 0.28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }
}

/// 3-star mastery indicator used on table cards and quiz results.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.stars,
    this.maxStars = 3,
    this.size = 22,
  });

  final int stars;
  final int maxStars;
  final double size;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    return Semantics(
      label: '$stars de $maxStars estrelas',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(maxStars, (int index) {
          final bool earned = index < stars;
          return Padding(
            padding: EdgeInsets.only(right: index < maxStars - 1 ? 3 : 0),
            child: Icon(
              earned ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: earned ? TabulandoColors.duckYellowRim : p.cardOutline,
            ),
          );
        }),
      ),
    );
  }
}

/// Pill-shaped gamification stat chip (Streak, XP, Stars).
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor, width: p.borderWidth),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: borderColor,
            offset: const Offset(0, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: p.ink,
              fontFeatures: TabulandoTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
