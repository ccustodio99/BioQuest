import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class CandyIconButton extends StatelessWidget {
  const CandyIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 48,
    this.iconSize,
    this.gradient,
    this.showBadge = false,
    this.badgeColor = const Color(0xFFFF5C5C),
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double? iconSize;
  final Gradient? gradient;
  final bool showBadge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final resolvedGradient = gradient ?? AppTheme.candyPulseGradient;
    final effectiveIconSize = iconSize ?? size * 0.46;
    final highlight = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: 0.6),
        Colors.white.withValues(alpha: 0.0),
      ],
    );

    Widget button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: resolvedGradient,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 2,
        ),
        boxShadow: [
          ...tokens.buttonShadows,
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: size * 0.12,
              left: size * 0.12,
              child: Container(
                width: size * 0.45,
                height: size * 0.45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: highlight,
                ),
              ),
            ),
            Icon(icon, color: Colors.white, size: effectiveIconSize),
            if (showBadge)
              Positioned(
                top: size * 0.1,
                right: size * 0.1,
                child: Container(
                  width: size * 0.18,
                  height: size * 0.18,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (onPressed == null) {
      button = Opacity(opacity: 0.6, child: button);
    }

    button = Material(
      color: Colors.transparent,
      child: InkResponse(
        onTap: onPressed,
        radius: size * 0.6,
        containedInkWell: true,
        highlightShape: BoxShape.circle,
        child: button,
      ),
    );

    if (tooltip == null || tooltip!.isEmpty) {
      return button;
    }

    return Tooltip(message: tooltip, child: button);
  }
}
