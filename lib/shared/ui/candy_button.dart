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
              boxShadow: enabled ? tokens.buttonShadows : null,
            ),
            child: Padding(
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
          ),
        ),
      ),
    );
  }
}
