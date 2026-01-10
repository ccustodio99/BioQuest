import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class BioBadge extends StatelessWidget {
  const BioBadge({
    super.key,
    required this.label,
    this.icon,
    this.value,
    this.gradient,
    this.inverse = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  final String label;
  final IconData? icon;
  final String? value;
  final Gradient? gradient;
  final bool inverse;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final baseGradient =
        gradient ??
        (inverse ? AppTheme.lockedStationGradient : tokens.worldGradient);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );
    final highlightGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: 0.28),
        Colors.white.withValues(alpha: 0.0),
      ],
    );

    return Semantics(
      label: value == null ? label : '$label $value',
      child: Container(
        decoration: BoxDecoration(
          gradient: baseGradient,
          borderRadius: BorderRadius.circular(tokens.chipRadius),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x47000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(tokens.chipRadius),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: highlightGradient),
                  ),
                ),
              ),
              Padding(
                padding: padding,
                child: DefaultTextStyle(
                  style: labelStyle ?? const TextStyle(color: Colors.white),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(label, overflow: TextOverflow.ellipsis),
                      ),
                      if (value != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          value!,
                          style: labelStyle?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
