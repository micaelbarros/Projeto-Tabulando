import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Duolingo-style tactile flat-3D pushable container with solid bottom extrusion,
/// springy press depression, Dark Mode & High-Contrast awareness, and Reduced Motion support.
class TactileSurface extends StatefulWidget {
  const TactileSurface({
    super.key,
    required this.child,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.rimColor,
    this.borderRadius = 20,
    this.rimHeight = 4,
    this.borderWidth,
    this.padding = const EdgeInsets.all(16),
    this.semanticLabel,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? rimColor;
  final double borderRadius;
  final double rimHeight;
  final double? borderWidth;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final bool enabled;

  @override
  State<TactileSurface> createState() => _TactileSurfaceState();
}

class _TactileSurfaceState extends State<TactileSurface> {
  bool _pressed = false;
  bool _hovered = false;

  bool get _interactive => widget.enabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    final Color bg = widget.backgroundColor ?? p.surface;
    final Color border = widget.borderColor ?? p.cardOutline;
    final Color rim = widget.rimColor ?? p.cardRim;
    final double effectiveBorderWidth = widget.borderWidth ?? p.borderWidth;

    final double offsetY =
        _pressed && _interactive && !p.reduceMotion ? widget.rimHeight : 0;
    final double activeRim = _pressed && _interactive ? 0 : widget.rimHeight;

    final Widget body = MouseRegion(
      cursor: _interactive ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) {
        setState(() {
          _hovered = false;
          _pressed = false;
        });
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _interactive ? (_) => _setPressed(true) : null,
        onTapUp: _interactive ? (_) => _setPressed(false) : null,
        onTapCancel: _interactive ? () => _setPressed(false) : null,
        onTap: _interactive
            ? () {
                HapticFeedback.lightImpact();
                widget.onTap?.call();
              }
            : null,
        child: Padding(
          padding: EdgeInsets.only(bottom: widget.rimHeight),
          child: AnimatedContainer(
            duration: p.anim(const Duration(milliseconds: 85)),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, offsetY, 0),
            decoration: BoxDecoration(
              color: _hovered && _interactive
                  ? Color.alphaBlend(
                      Colors.white.withValues(alpha: p.isDark ? 0.06 : 0.08),
                      bg,
                    )
                  : bg,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: border,
                width: effectiveBorderWidth,
              ),
              boxShadow: activeRim > 0
                  ? <BoxShadow>[
                      BoxShadow(
                        color: rim,
                        offset: Offset(0, activeRim),
                        blurRadius: 0,
                        spreadRadius: 0,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    if (widget.semanticLabel == null && !_interactive) {
      return body;
    }

    return Semantics(
      button: _interactive,
      enabled: _interactive,
      label: widget.semanticLabel,
      child: body,
    );
  }
}

/// Primary chunky 3D push-button following the Tabulando design system.
class TactileButton extends StatelessWidget {
  const TactileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = TabulandoColors.meadowGreen,
    this.rimColor = TabulandoColors.meadowGreenRim,
    this.foregroundColor = Colors.white,
    this.borderColor,
    this.expanded = false,
    this.minHeight = 54,
  }) : _isSecondary = false;

  const TactileButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.minHeight = 54,
  })  : backgroundColor = null,
        rimColor = null,
        foregroundColor = null,
        borderColor = null,
        _isSecondary = true;

  const TactileButton.sky({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.minHeight = 54,
  })  : backgroundColor = TabulandoColors.skyBlue,
        rimColor = TabulandoColors.skyBlueRim,
        foregroundColor = Colors.white,
        borderColor = TabulandoColors.skyBlueRim,
        _isSecondary = false;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? rimColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final bool expanded;
  final double minHeight;
  final bool _isSecondary;

  @override
  Widget build(BuildContext context) {
    final TabulandoPalette p = TabulandoPalette.of(context);
    final bool enabled = onPressed != null;

    final Color baseBg = _isSecondary
        ? p.surface
        : (backgroundColor ?? TabulandoColors.meadowGreen);
    final Color baseRim =
        _isSecondary ? p.cardRim : (rimColor ?? TabulandoColors.meadowGreenRim);
    final Color baseBorder =
        _isSecondary ? p.cardOutline : (borderColor ?? baseRim);
    final Color baseFg = _isSecondary ? p.ink : (foregroundColor ?? Colors.white);

    final Color effectiveBg = enabled ? baseBg : p.cardOutline;
    final Color effectiveRim = enabled ? baseRim : p.cardRim;
    final Color effectiveBorder = enabled ? baseBorder : p.cardRim;
    final Color effectiveFg = enabled ? baseFg : p.mutedInk;

    final Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight - 4),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, color: effectiveFg, size: 22),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: effectiveFg,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );

    final Widget button = TactileSurface(
      onTap: onPressed,
      enabled: enabled,
      backgroundColor: effectiveBg,
      borderColor: effectiveBorder,
      rimColor: effectiveRim,
      borderRadius: 18,
      rimHeight: 4,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      semanticLabel: label,
      child: content,
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
