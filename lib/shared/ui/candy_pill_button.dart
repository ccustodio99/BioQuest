import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class CandyPillButton extends StatefulWidget {
  const CandyPillButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.gradient,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 26),
    this.textStyle,
    this.semanticLabel,
    this.minHeight = 52,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final String? semanticLabel;
  final double minHeight;

  @override
  State<CandyPillButton> createState() => _CandyPillButtonState();
}

class _CandyPillButtonState extends State<CandyPillButton> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final enabled = widget.onPressed != null;
    final borderRadius = BorderRadius.circular(tokens.buttonRadius);
    final decorationGradient =
        widget.gradient ??
        (enabled ? tokens.primaryCtaGradient : tokens.disabledButtonGradient);
    final highlightGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: enabled ? 0.35 : 0.16),
        Colors.white.withValues(alpha: 0.0),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      child: AnimatedScale(
        scale: _pressed && enabled ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: _setPressed,
            borderRadius: borderRadius,
            child: Ink(
              decoration: BoxDecoration(
                gradient: decorationGradient,
                borderRadius: borderRadius,
                border: Border.all(
                  color: Colors.white.withValues(alpha: enabled ? 0.35 : 0.18),
                  width: 1.4,
                ),
                boxShadow: enabled
                    ? [tokens.softShadow, tokens.glowShadow]
                    : null,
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
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: widget.minHeight),
                    child: Padding(
                      padding: widget.padding,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.label,
                            style:
                                widget.textStyle ??
                                theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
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
