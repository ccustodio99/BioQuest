import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class BioCandyPanel extends StatelessWidget {
  const BioCandyPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.gradient,
    this.borderColor,
    this.radius,
    this.shadows,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Gradient? gradient;
  final Color? borderColor;
  final double? radius;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final borderRadius = BorderRadius.circular(radius ?? tokens.panelRadius);
    final highlightGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: AppTheme.panelScrimOpacity),
        Colors.white.withValues(alpha: AppTheme.panelScrimOpacity * 0.2),
      ],
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: gradient ?? tokens.panelGradient,
        borderRadius: borderRadius,
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.18),
        ),
        boxShadow: shadows ?? AppTheme.standardShadowPreset,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: highlightGradient),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}
