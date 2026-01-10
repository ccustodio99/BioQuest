import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class BackgroundScrim extends StatelessWidget {
  const BackgroundScrim({
    super.key,
    required this.child,
    this.backgroundAsset = 'assets/backgrounds/background.png',
    this.gradient,
    this.backgroundOpacity = 1.0,
    this.scrimOpacity,
    this.vignetteOpacity,
    this.scrimColor,
    this.decorations,
  });

  final Widget child;
  final String backgroundAsset;
  final Gradient? gradient;
  final double backgroundOpacity;
  final double? scrimOpacity;
  final double? vignetteOpacity;
  final Color? scrimColor;
  final Widget? decorations;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final resolvedScrim = (scrimOpacity ?? tokens.scrimOpacity).clamp(0.0, 1.0);
    final resolvedVignette = (vignetteOpacity ?? tokens.vignetteOpacity).clamp(
      0.0,
      1.0,
    );
    final baseScrimColor = scrimColor ?? tokens.scrimColor;

    return Container(
      decoration: BoxDecoration(
        gradient: gradient ?? AppTheme.backgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: backgroundOpacity.clamp(0.0, 1.0),
              child: Image.asset(
                backgroundAsset,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
          if (decorations != null) Positioned.fill(child: decorations!),
          if (resolvedScrim > 0)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: baseScrimColor.withValues(alpha: resolvedScrim),
                ),
              ),
            ),
          if (resolvedVignette > 0)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.2),
                    radius: 1.05,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: resolvedVignette),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
