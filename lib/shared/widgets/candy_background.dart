import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class CandyBackground extends StatelessWidget {
  const CandyBackground({
    super.key,
    required this.child,
    this.gradient,
    this.backgroundAsset,
    this.backgroundOpacity = 0.4,
    this.tileAsset,
    this.tileOpacity = 0.18,
  });

  final Widget child;
  final Gradient? gradient;
  final String? backgroundAsset;
  final double backgroundOpacity;
  final String? tileAsset;
  final double tileOpacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient ?? AppTheme.backgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (backgroundAsset != null)
            Positioned.fill(
              child: Opacity(
                opacity: backgroundOpacity.clamp(0.0, 1.0),
                child: Image.asset(
                  backgroundAsset!,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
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
          Padding(padding: const EdgeInsets.all(0), child: child),
        ],
      ),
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
