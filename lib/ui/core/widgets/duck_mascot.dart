import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Emotional pose for the Tabulando Duck mascot.
enum DuckMood {
  happy('assets/images/pato_feliz.jpg'),
  celebrating('assets/images/pato_comemorando.jpg'),
  thinking('assets/images/pato_pensando.jpg');

  const DuckMood(this.assetPath);

  final String assetPath;
}

/// Framed Duck mascot with smooth animated mood transitions.
class DuckMascot extends StatelessWidget {
  const DuckMascot({
    super.key,
    this.mood = DuckMood.happy,
    this.size = 88,
    this.ringColor = TabulandoColors.duckYellow,
  });

  final DuckMood mood;
  final double size;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey<DuckMood>(mood),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: ringColor, width: 3.5),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: ringColor.withValues(alpha: 0.35),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        padding: EdgeInsets.all(size * 0.06),
        child: ClipOval(
          child: Image.asset(
            mood.assetPath,
            fit: BoxFit.contain,
            semanticLabel: 'Pato mascote do Tabulando',
            errorBuilder: (BuildContext context, Object error, StackTrace? _) {
              return const Center(
                child: Text('🦆', style: TextStyle(fontSize: 40)),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Mascot paired with a cheerful speech bubble card.
class DuckSpeechCard extends StatelessWidget {
  const DuckSpeechCard({
    super.key,
    required this.message,
    this.subtitle,
    this.mood = DuckMood.happy,
    this.mascotSize = 84,
    this.backgroundColor = TabulandoColors.softYellow,
    this.borderColor = const Color(0xFFFFE082),
    this.trailing,
  });

  final String message;
  final String? subtitle;
  final DuckMood mood;
  final double mascotSize;
  final Color backgroundColor;
  final Color borderColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: borderColor,
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          DuckMascot(mood: mood, size: mascotSize),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: TabulandoColors.cardOutline,
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                      height: 1.25,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: TabulandoColors.mutedInk,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}
