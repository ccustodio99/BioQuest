import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class CandyCard extends StatelessWidget {
  const CandyCard({
    super.key,
    required this.child,
    this.gradient,
    this.highlighted = false,
    this.onTap,
    this.width,
    this.padding = const EdgeInsets.all(18),
    this.borderColor,
  });

  final Widget child;
  final Gradient? gradient;
  final bool highlighted;
  final VoidCallback? onTap;
  final double? width;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final decorationGradient = gradient ?? tokens.stationGradient;
    final effectiveBorderColor =
        borderColor ?? Colors.white.withOpacity(highlighted ? 0.45 : 0.25);
    final borderRadius = BorderRadius.circular(tokens.panelRadius);

    final cardContent = Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Ink(
          decoration: BoxDecoration(
            gradient: decorationGradient,
            borderRadius: borderRadius,
            border: Border.all(color: effectiveBorderColor),
            boxShadow: [tokens.softShadow, tokens.glowShadow],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (width == null) {
      return cardContent;
    }

    return SizedBox(width: width, child: cardContent);
  }
}
