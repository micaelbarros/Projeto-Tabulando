import 'dart:math';

import 'package:flutter/material.dart';

import '../../../domain/models/duck_customization.dart';
import '../theme/app_theme.dart';

/// Emotional pose for the Tabulando Duck mascot.
enum DuckMood {
  happy('assets/images/pato_feliz.jpg'),
  celebrating('assets/images/pato_comemorando.jpg'),
  thinking('assets/images/pato_pensando.jpg');

  const DuckMood(this.assetPath);

  final String assetPath;
}

/// Framed Duck mascot with smooth animated mood transitions and live
/// vector-painted hats, outfits, accessories, and backdrop ring!
class DuckMascot extends StatelessWidget {
  const DuckMascot({
    super.key,
    this.mood = DuckMood.happy,
    this.size = 88,
    this.ringColor,
    this.customization = const DuckCustomization(),
  });

  final DuckMood mood;
  final double size;
  final Color? ringColor;
  final DuckCustomization customization;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    final Color effectiveRing =
        ringColor ?? Color(customization.backdrop.colorValue);
    final Color backdropTint = Color(customization.backdrop.tintValue);

    return AnimatedSwitcher(
      duration: p.anim(const Duration(milliseconds: 240)),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (Widget child, Animation<double> animation) {
        if (p.reduceMotion) return child;
        return ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey<String>(
          '${mood.name}_${customization.hat.name}_${customization.outfit.name}_${customization.accessory.name}_${customization.backdrop.name}',
        ),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: effectiveRing, width: max(2.5, size * 0.04)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: effectiveRing.withValues(alpha: 0.35),
              offset: Offset(0, max(2.5, size * 0.045)),
              blurRadius: 0,
            ),
          ],
        ),
        padding: EdgeInsets.all(size * 0.04),
        child: ClipOval(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Subtle radial tint behind pure-white duck card
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: <Color>[Colors.white, Colors.white, backdropTint],
                    stops: const <double>[0.0, 0.78, 1.0],
                  ),
                ),
              ),
              // Base Duck illustration
              Padding(
                padding: EdgeInsets.all(size * 0.02),
                child: Image.asset(
                  mood.assetPath,
                  fit: BoxFit.contain,
                  semanticLabel: 'Pato mascote do Tabulando',
                  errorBuilder:
                      (BuildContext context, Object error, StackTrace? _) {
                    return const Center(
                      child: Text('🦆', style: TextStyle(fontSize: 40)),
                    );
                  },
                ),
              ),
              // Vector clothing, hats, glasses & aura painted cleanly to scale
              if (customization.hat != DuckHat.none ||
                  customization.outfit != DuckOutfit.classic ||
                  customization.accessory != DuckAccessory.none)
                CustomPaint(
                  painter: _DuckWardrobePainter(customization: customization),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuckWardrobePainter extends CustomPainter {
  const _DuckWardrobePainter({required this.customization});

  final DuckCustomization customization;

  static const Color _outlineColor = Color(0xFF4A2511);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double stroke = max(1.4, w * 0.022);

    // 1. Aura / Headphones behind or around head
    if (customization.accessory == DuckAccessory.starAura) {
      _drawStarAura(canvas, w, h);
    }

    // 2. Outfits over neck/chest area
    switch (customization.outfit) {
      case DuckOutfit.classic:
        break;
      case DuckOutfit.superhero:
        _drawSuperheroOutfit(canvas, w, h, stroke);
      case DuckOutfit.bowtie:
        _drawBowtie(canvas, w, h, stroke);
      case DuckOutfit.astronaut:
        _drawAstronautCollar(canvas, w, h, stroke);
      case DuckOutfit.jersey:
        _drawSportsJersey(canvas, w, h, stroke);
    }

    // 3. Eyewear & Headphones
    switch (customization.accessory) {
      case DuckAccessory.none:
      case DuckAccessory.starAura:
        break;
      case DuckAccessory.glasses:
        _drawGeniusGlasses(canvas, w, h, stroke);
      case DuckAccessory.sunglasses:
        _drawSunglasses(canvas, w, h, stroke);
      case DuckAccessory.headphones:
        _drawHeadphones(canvas, w, h, stroke);
    }

    // 4. Hats on top of head
    switch (customization.hat) {
      case DuckHat.none:
        break;
      case DuckHat.cap:
        _drawBlueCap(canvas, w, h, stroke);
      case DuckHat.wizard:
        _drawWizardHat(canvas, w, h, stroke);
      case DuckHat.crown:
        _drawGoldenCrown(canvas, w, h, stroke);
      case DuckHat.gradCap:
        _drawGradCap(canvas, w, h, stroke);
      case DuckHat.partyHat:
        _drawPartyHat(canvas, w, h, stroke);
    }
  }

  Paint _fill(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  Paint _line(double stroke, [Color color = _outlineColor]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  void _drawStarAura(Canvas canvas, double w, double h) {
    final List<(double, double, double, Color)> stars =
        <(double, double, double, Color)>[
      (0.14, 0.24, 0.055, const Color(0xFFFFD43B)),
      (0.86, 0.22, 0.06, const Color(0xFF1CB0F6)),
      (0.13, 0.62, 0.048, const Color(0xFF58CC02)),
      (0.87, 0.64, 0.052, const Color(0xFFFF9600)),
      (0.50, 0.07, 0.045, const Color(0xFFFFD43B)),
    ];
    for (final (double rx, double ry, double r, Color color) in stars) {
      _drawSparkle(canvas, Offset(w * rx, h * ry), w * r, color);
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
    final Path path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, _fill(color));
    canvas.drawPath(path, _line(max(0.9, radius * 0.22)));
  }

  void _drawSuperheroOutfit(Canvas canvas, double w, double h, double stroke) {
    // Red hero cape collar & wings behind chest + gold lightning shield
    final Path cape = Path()
      ..moveTo(w * 0.31, h * 0.54)
      ..quadraticBezierTo(w * 0.20, h * 0.70, w * 0.24, h * 0.84)
      ..quadraticBezierTo(w * 0.50, h * 0.76, w * 0.76, h * 0.84)
      ..quadraticBezierTo(w * 0.80, h * 0.70, w * 0.69, h * 0.54)
      ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.31, h * 0.54)
      ..close();
    canvas.drawPath(cape, _fill(const Color(0xFFFF4B4B)));
    canvas.drawPath(cape, _line(stroke));

    // Gold emblem on chest
    final Path badge = Path()
      ..moveTo(w * 0.43, h * 0.61)
      ..lineTo(w * 0.57, h * 0.61)
      ..lineTo(w * 0.59, h * 0.68)
      ..lineTo(w * 0.50, h * 0.75)
      ..lineTo(w * 0.41, h * 0.68)
      ..close();
    canvas.drawPath(badge, _fill(const Color(0xFFFFD43B)));
    canvas.drawPath(badge, _line(stroke * 0.85));
  }

  void _drawBowtie(Canvas canvas, double w, double h, double stroke) {
    final Path leftWing = Path()
      ..moveTo(w * 0.50, h * 0.61)
      ..lineTo(w * 0.35, h * 0.55)
      ..quadraticBezierTo(w * 0.33, h * 0.61, w * 0.35, h * 0.68)
      ..close();
    final Path rightWing = Path()
      ..moveTo(w * 0.50, h * 0.61)
      ..lineTo(w * 0.65, h * 0.55)
      ..quadraticBezierTo(w * 0.67, h * 0.61, w * 0.65, h * 0.68)
      ..close();
    canvas.drawPath(leftWing, _fill(const Color(0xFF7C3AED)));
    canvas.drawPath(rightWing, _fill(const Color(0xFF7C3AED)));
    canvas.drawPath(leftWing, _line(stroke));
    canvas.drawPath(rightWing, _line(stroke));

    final Rect knot = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.61),
      width: w * 0.09,
      height: h * 0.09,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(knot, Radius.circular(w * 0.03)),
      _fill(const Color(0xFFFFD43B)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(knot, Radius.circular(w * 0.03)),
      _line(stroke * 0.9),
    );
  }

  void _drawAstronautCollar(Canvas canvas, double w, double h, double stroke) {
    final RRect collar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.55, w * 0.40, h * 0.14),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(collar, _fill(const Color(0xFFE2E8F0)));
    canvas.drawRRect(collar, _line(stroke));

    // Control panel buttons on astronaut chest
    final RRect panel = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.39, h * 0.64, w * 0.22, h * 0.13),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(panel, _fill(const Color(0xFF1E293B)));
    canvas.drawRRect(panel, _line(stroke * 0.8));

    canvas.drawCircle(
      Offset(w * 0.45, h * 0.705),
      w * 0.025,
      _fill(const Color(0xFF1CB0F6)),
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.705),
      w * 0.025,
      _fill(const Color(0xFF58CC02)),
    );
    canvas.drawCircle(
      Offset(w * 0.55, h * 0.705),
      w * 0.025,
      _fill(const Color(0xFFFF4B4B)),
    );
  }

  void _drawSportsJersey(Canvas canvas, double w, double h, double stroke) {
    final Path shirt = Path()
      ..moveTo(w * 0.32, h * 0.56)
      ..quadraticBezierTo(w * 0.50, h * 0.64, w * 0.68, h * 0.56)
      ..lineTo(w * 0.71, h * 0.77)
      ..quadraticBezierTo(w * 0.50, h * 0.83, w * 0.29, h * 0.77)
      ..close();
    canvas.drawPath(shirt, _fill(const Color(0xFF1CB0F6)));
    canvas.drawPath(shirt, _line(stroke));

    // Gold collar stripe
    final Path stripe = Path()
      ..moveTo(w * 0.34, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.66, w * 0.66, h * 0.58);
    canvas.drawPath(stripe, _line(stroke * 1.4, const Color(0xFFFFD43B)));

    // Number "10" painted centered on chest
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: '10',
        style: TextStyle(
          color: Colors.white,
          fontSize: w * 0.14,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(w * 0.50 - tp.width / 2, h * 0.69 - tp.height / 2),
    );
  }

  void _drawGeniusGlasses(Canvas canvas, double w, double h, double stroke) {
    final double r = w * 0.105;
    final Offset leftCenter = Offset(w * 0.39, h * 0.36);
    final Offset rightCenter = Offset(w * 0.61, h * 0.36);

    canvas.drawCircle(
      leftCenter,
      r,
      _fill(const Color(0xFF1CB0F6).withValues(alpha: 0.18)),
    );
    canvas.drawCircle(
      rightCenter,
      r,
      _fill(const Color(0xFF1CB0F6).withValues(alpha: 0.18)),
    );
    canvas.drawCircle(leftCenter, r, _line(stroke * 1.15, const Color(0xFF1E293B)));
    canvas.drawCircle(rightCenter, r, _line(stroke * 1.15, const Color(0xFF1E293B)));

    // Bridge
    canvas.drawLine(
      Offset(leftCenter.dx + r * 0.9, leftCenter.dy),
      Offset(rightCenter.dx - r * 0.9, rightCenter.dy),
      _line(stroke * 1.1, const Color(0xFF1E293B)),
    );
  }

  void _drawSunglasses(Canvas canvas, double w, double h, double stroke) {
    final RRect leftLens = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.27, h * 0.29, w * 0.20, h * 0.13),
      Radius.circular(w * 0.04),
    );
    final RRect rightLens = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.53, h * 0.29, w * 0.20, h * 0.13),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(leftLens, _fill(const Color(0xFF0F172A)));
    canvas.drawRRect(rightLens, _fill(const Color(0xFF0F172A)));
    canvas.drawRRect(leftLens, _line(stroke));
    canvas.drawRRect(rightLens, _line(stroke));

    // Top bar
    canvas.drawLine(
      Offset(w * 0.26, h * 0.31),
      Offset(w * 0.74, h * 0.31),
      _line(stroke * 1.2, const Color(0xFF0F172A)),
    );

    // Cool white specular diagonal shine
    final Paint shine = _line(stroke * 0.7, Colors.white.withValues(alpha: 0.7));
    canvas.drawLine(Offset(w * 0.31, h * 0.39), Offset(w * 0.38, h * 0.32), shine);
    canvas.drawLine(Offset(w * 0.57, h * 0.39), Offset(w * 0.64, h * 0.32), shine);
  }

  void _drawHeadphones(Canvas canvas, double w, double h, double stroke) {
    final Rect archRect = Rect.fromLTWH(w * 0.23, h * 0.11, w * 0.54, h * 0.44);
    canvas.drawArc(
      archRect,
      pi,
      pi,
      false,
      _line(stroke * 2.2, const Color(0xFF1CB0F6)),
    );
    canvas.drawArc(
      archRect,
      pi,
      pi,
      false,
      _line(stroke * 0.7, _outlineColor),
    );

    final RRect leftCup = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.28, w * 0.09, h * 0.17),
      Radius.circular(w * 0.04),
    );
    final RRect rightCup = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.73, h * 0.28, w * 0.09, h * 0.17),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(leftCup, _fill(const Color(0xFF1CB0F6)));
    canvas.drawRRect(rightCup, _fill(const Color(0xFF1CB0F6)));
    canvas.drawRRect(leftCup, _line(stroke));
    canvas.drawRRect(rightCup, _line(stroke));
  }

  void _drawBlueCap(Canvas canvas, double w, double h, double stroke) {
    final Path dome = Path()
      ..moveTo(w * 0.29, h * 0.21)
      ..quadraticBezierTo(w * 0.50, h * 0.04, w * 0.71, h * 0.21)
      ..close();
    canvas.drawPath(dome, _fill(const Color(0xFF1CB0F6)));
    canvas.drawPath(dome, _line(stroke));

    // Visor pointing playfully to the right
    final Path brim = Path()
      ..moveTo(w * 0.27, h * 0.20)
      ..quadraticBezierTo(w * 0.56, h * 0.17, w * 0.80, h * 0.23)
      ..quadraticBezierTo(w * 0.60, h * 0.27, w * 0.28, h * 0.22)
      ..close();
    canvas.drawPath(brim, _fill(const Color(0xFF1899D6)));
    canvas.drawPath(brim, _line(stroke));

    // Top button
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.11),
      w * 0.025,
      _fill(const Color(0xFFFFD43B)),
    );
  }

  void _drawWizardHat(Canvas canvas, double w, double h, double stroke) {
    final Path cone = Path()
      ..moveTo(w * 0.30, h * 0.20)
      ..lineTo(w * 0.54, h * 0.02)
      ..lineTo(w * 0.70, h * 0.20)
      ..close();
    canvas.drawPath(cone, _fill(const Color(0xFF7C3AED)));
    canvas.drawPath(cone, _line(stroke));

    final Rect brim = Rect.fromLTWH(w * 0.22, h * 0.17, w * 0.56, h * 0.075);
    canvas.drawOval(brim, _fill(const Color(0xFF5B21B6)));
    canvas.drawOval(brim, _line(stroke));

    // Tiny golden star on hat
    _drawSparkle(canvas, Offset(w * 0.51, h * 0.12), w * 0.045, const Color(0xFFFFD43B));
  }

  void _drawGoldenCrown(Canvas canvas, double w, double h, double stroke) {
    final Path crown = Path()
      ..moveTo(w * 0.33, h * 0.21)
      ..lineTo(w * 0.31, h * 0.08)
      ..lineTo(w * 0.42, h * 0.14)
      ..lineTo(w * 0.50, h * 0.05)
      ..lineTo(w * 0.58, h * 0.14)
      ..lineTo(w * 0.69, h * 0.08)
      ..lineTo(w * 0.67, h * 0.21)
      ..close();
    canvas.drawPath(crown, _fill(const Color(0xFFFFD43B)));
    canvas.drawPath(crown, _line(stroke));

    canvas.drawCircle(
      Offset(w * 0.50, h * 0.165),
      w * 0.025,
      _fill(const Color(0xFFFF4B4B)),
    );
  }

  void _drawGradCap(Canvas canvas, double w, double h, double stroke) {
    final Path board = Path()
      ..moveTo(w * 0.50, h * 0.04)
      ..lineTo(w * 0.78, h * 0.14)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.22, h * 0.14)
      ..close();
    canvas.drawPath(board, _fill(const Color(0xFF1E293B)));
    canvas.drawPath(board, _line(stroke));

    // Gold tassel hanging on right
    canvas.drawLine(
      Offset(w * 0.50, h * 0.13),
      Offset(w * 0.74, h * 0.16),
      _line(stroke * 0.9, const Color(0xFFFFD43B)),
    );
    canvas.drawLine(
      Offset(w * 0.74, h * 0.16),
      Offset(w * 0.75, h * 0.25),
      _line(stroke * 1.1, const Color(0xFFFFD43B)),
    );
    canvas.drawCircle(
      Offset(w * 0.75, h * 0.26),
      w * 0.025,
      _fill(const Color(0xFFFF9600)),
    );
  }

  void _drawPartyHat(Canvas canvas, double w, double h, double stroke) {
    final Path cone = Path()
      ..moveTo(w * 0.35, h * 0.21)
      ..lineTo(w * 0.50, h * 0.03)
      ..lineTo(w * 0.65, h * 0.21)
      ..close();
    canvas.drawPath(cone, _fill(const Color(0xFFEC4899)));
    canvas.drawPath(cone, _line(stroke));

    canvas.drawCircle(
      Offset(w * 0.46, h * 0.15),
      w * 0.022,
      _fill(const Color(0xFFFFD43B)),
    );
    canvas.drawCircle(
      Offset(w * 0.54, h * 0.16),
      w * 0.022,
      _fill(const Color(0xFF1CB0F6)),
    );
    // Pompom on tip
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.035),
      w * 0.035,
      _fill(const Color(0xFFFFD43B)),
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.035),
      w * 0.035,
      _line(stroke * 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _DuckWardrobePainter oldDelegate) {
    return oldDelegate.customization.hat != customization.hat ||
        oldDelegate.customization.outfit != customization.outfit ||
        oldDelegate.customization.accessory != customization.accessory ||
        oldDelegate.customization.backdrop != customization.backdrop;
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
    this.customization = const DuckCustomization(),
    this.backgroundColor,
    this.borderColor,
    this.trailing,
  });

  final String message;
  final String? subtitle;
  final DuckMood mood;
  final double mascotSize;
  final DuckCustomization customization;
  final Color? backgroundColor;
  final Color? borderColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    final Color bg = backgroundColor ?? p.softYellow;
    final Color border = borderColor ?? p.yellowBorder;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: p.borderWidth),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: border,
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          DuckMascot(
            mood: mood,
            size: mascotSize,
            customization: customization,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: p.cardOutline,
                  width: p.borderWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: p.ink,
                      height: 1.25,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: p.mutedInk,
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
