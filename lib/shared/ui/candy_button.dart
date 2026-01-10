import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class CandyButton extends StatelessWidget {
  const CandyButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.gradient,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
    this.textStyle,
    this.semanticLabel,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final enabled = onPressed != null;
    final borderRadius = BorderRadius.circular(tokens.pillRadius);
    final decorationGradient =
        gradient ??
        (enabled ? tokens.buttonGradient : tokens.disabledButtonGradient);
    final highlightGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: enabled ? 0.35 : 0.18),
        Colors.white.withValues(alpha: 0.0),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: borderRadius,
          child: Ink(
            decoration: BoxDecoration(
              gradient: decorationGradient,
              borderRadius: borderRadius,
              border: Border.all(
                color: Colors.white.withValues(alpha: enabled ? 0.28 : 0.2),
                width: 1.4,
              ),
              boxShadow: enabled ? tokens.buttonShadows : null,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: borderRadius,
                        gradient: highlightGradient,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: padding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style:
                            textStyle ??
                            theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
