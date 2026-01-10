import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/background_scrim.dart';

class CandyBackground extends StatelessWidget {
  const CandyBackground({
    super.key,
    required this.child,
    this.gradient,
    this.backgroundAsset,
    this.backgroundOpacity = 0.4,
    this.tileAsset,
    this.tileOpacity = 0.18,
    this.scrimOpacity,
    this.vignetteOpacity,
    this.showDecorations = true,
  });

  final Widget child;
  final Gradient? gradient;
  final String? backgroundAsset;
  final double backgroundOpacity;
  final String? tileAsset;
  final double tileOpacity;
  final double? scrimOpacity;
  final double? vignetteOpacity;
  final bool showDecorations;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;

    final decorations = (showDecorations || tileAsset != null)
        ? Stack(
            fit: StackFit.expand,
            children: [
              if (tileAsset != null)
                Positioned.fill(
                  child: Opacity(
                    opacity: tileOpacity.clamp(0.0, 1.0),
                    child: Image.asset(
                      tileAsset!,
                      repeat: ImageRepeat.repeat,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
              if (showDecorations) ...[
                const PositionedGlowingOrb(
                  alignment: Alignment(-0.9, -0.95),
                  size: 140,
                  color: Color(0xFFE7B4FF),
                  blur: 28,
                ),
                const PositionedGlowingOrb(
                  alignment: Alignment(0.8, -0.6),
                  size: 120,
                  color: Color(0xFF6BF2CC),
                  blur: 32,
                ),
                const PositionedGlowingOrb(
                  alignment: Alignment(0.4, 0.7),
                  size: 180,
                  color: Color(0xFFFFC365),
                  blur: 38,
                ),
                const PositionedCandySpark(
                  alignment: Alignment(-0.2, -0.1),
                  size: 34,
                  opacity: 0.4,
                ),
                const PositionedCandySpark(
                  alignment: Alignment(0.6, 0.25),
                  size: 26,
                  opacity: 0.35,
                ),
                const PositionedCandySpark(
                  alignment: Alignment(0.1, 0.8),
                  size: 28,
                  opacity: 0.3,
                ),
              ],
            ],
          )
        : null;

    return BackgroundScrim(
      backgroundAsset: backgroundAsset ?? 'assets/backgrounds/background.png',
      gradient: gradient ?? AppTheme.backgroundGradient,
      backgroundOpacity: backgroundOpacity,
      scrimOpacity: scrimOpacity ?? tokens.scrimOpacity,
      vignetteOpacity: vignetteOpacity ?? tokens.vignetteOpacity,
      decorations: decorations,
      child: child,
    );
  }
}

class PositionedGlowingOrb extends StatelessWidget {
  const PositionedGlowingOrb({
    super.key,
    required this.alignment,
    required this.size,
    required this.color,
    required this.blur,
  });

  final Alignment alignment;
  final double size;
  final Color color;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.4),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.45),
              blurRadius: blur,
              spreadRadius: size * 0.08,
            ),
          ],
        ),
      ),
    );
  }
}

class PositionedCandySpark extends StatelessWidget {
  const PositionedCandySpark({
    super.key,
    required this.alignment,
    required this.size,
    this.color = Colors.white,
    this.opacity = 0.35,
  });

  final Alignment alignment;
  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Icon(
        Icons.auto_awesome,
        size: size,
        color: color.withOpacity(opacity),
      ),
    );
  }
}
