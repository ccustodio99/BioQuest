import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.count,
    this.total = 3,
    this.size = 18,
    this.spacing = 8,
    this.animate = false,
    this.animationDuration = const Duration(milliseconds: 750),
  });

  final int count;
  final int total;
  final double size;
  final double spacing;
  final bool animate;
  final Duration animationDuration;

  @override
  Widget build(BuildContext context) {
    final normalizedCount = count.clamp(0, total);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (index) {
        final filled = index < normalizedCount;
        final gradient = filled
            ? AppTheme.unlockedStationGradient
            : AppTheme.lockedStationGradient;

        Widget buildStar(double glowStrength) {
          return Container(
            width: size * 1.6,
            height: size * 1.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                const BoxShadow(
                  color: Color(0x47000000),
                  blurRadius: 10,
                  offset: Offset(0, 6),
                ),
                if (filled)
                  BoxShadow(
                    color: Colors.amberAccent.withValues(
                      alpha: 0.28 * glowStrength,
                    ),
                    blurRadius: 12 * glowStrength,
                    spreadRadius: 0.5 * glowStrength,
                  ),
              ],
            ),
            child: Icon(
              filled ? Icons.star : Icons.star_border,
              color: Colors.white,
              size: size,
            ),
          );
        }

        Widget star = buildStar(1);
        if (animate) {
          final start = (index * 0.1).clamp(0.0, 0.5);
          star = TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.78, end: 1.0),
            duration: animationDuration,
            curve: Interval(start, 1.0, curve: Curves.easeOutBack),
            builder: (context, value, child) =>
                Transform.scale(scale: value, child: buildStar(value)),
          );
        }

        return Padding(
          padding: EdgeInsets.only(right: index == total - 1 ? 0 : spacing),
          child: Semantics(
            label: 'Star ${index + 1}',
            value: filled ? 'filled' : 'empty',
            child: star,
          ),
        );
      }),
    );
  }
}
