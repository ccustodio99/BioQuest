import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class CandyChip extends StatelessWidget {
  const CandyChip({
    super.key,
    required this.label,
    this.icon,
    this.value,
    this.gradient,
    this.inverse = false,
  });

  final String label;
  final IconData? icon;
  final String? value;
  final Gradient? gradient;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final textColor = Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: inverse ? null : (gradient ?? tokens.primaryCtaGradient),
        color: inverse ? Colors.white12 : null,
        borderRadius: BorderRadius.circular(tokens.chipRadius),
        border: Border.all(color: Colors.white24),
        boxShadow: [tokens.softShadow],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: textColor),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 6),
            Text(
              value!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: textColor.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
