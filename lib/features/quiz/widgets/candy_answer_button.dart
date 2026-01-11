import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/shake_effect.dart';

enum AnswerIconStyle { radio, checkbox, toggle }

class CandyAnswerButton extends StatefulWidget {
  const CandyAnswerButton({
    super.key,
    required this.label,
    required this.textStyle,
    required this.iconStyle,
    this.selected = false,
    this.correct = false,
    this.submitted = false,
    this.shake = false,
    this.reduceMotion = false,
    this.onTap,
  });

  final String label;
  final TextStyle textStyle;
  final AnswerIconStyle iconStyle;
  final bool selected;
  final bool correct;
  final bool submitted;
  final bool shake;
  final bool reduceMotion;
  final VoidCallback? onTap;

  @override
  State<CandyAnswerButton> createState() => _CandyAnswerButtonState();
}

class _CandyAnswerButtonState extends State<CandyAnswerButton> {
  bool _pressed = false;

  void _updatePressed(bool pressed) {
    if (_pressed == pressed) {
      return;
    }
    setState(() {
      _pressed = pressed;
    });
  }

  IconData _buildIcon() {
    if (widget.correct && widget.submitted) {
      return Icons.check_circle;
    }
    if (widget.shake && widget.selected) {
      return Icons.cancel;
    }
    switch (widget.iconStyle) {
      case AnswerIconStyle.checkbox:
        return widget.selected
            ? Icons.check_box
            : Icons.check_box_outline_blank;
      case AnswerIconStyle.toggle:
        return widget.selected ? Icons.check_circle : Icons.circle_outlined;
      case AnswerIconStyle.radio:
        return widget.selected
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final hasFeedback = widget.submitted && (widget.correct || widget.selected);
    final gradient = widget.correct && widget.submitted
        ? AppTheme.unlockedStationGradient
        : (widget.shake && widget.selected)
        ? AppTheme.failureGradient
        : (widget.selected && !widget.submitted
              ? AppTheme.worldInfoGradient
              : null);
    final borderColor = widget.correct && widget.submitted
        ? const Color(0xFF7CF3D8)
        : (widget.shake && widget.selected)
        ? const Color(0xFFFF6B6B)
        : (widget.selected
              ? Colors.white.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.2));
    final borderWidth = hasFeedback ? 1.6 : 1.1;
    final shadows = widget.correct && widget.submitted
        ? [
            tokens.glowShadow.copyWith(
              color: const Color(0xFF7CF3D8).withValues(alpha: 0.65),
            ),
          ]
        : (widget.shake && widget.selected
              ? [
                  tokens.glowShadow.copyWith(
                    color: const Color(0xFFFF6B6B).withValues(alpha: 0.65),
                  ),
                ]
              : [tokens.softShadow]);

    final targetScale = widget.reduceMotion
        ? 1.0
        : (widget.correct && widget.submitted ? 1.04 : 1.0);
    final pressScale = !_isInteractive || widget.reduceMotion
        ? 1.0
        : (_pressed ? 0.96 : 1.0);
    final scale = targetScale * pressScale;
    final duration = widget.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    final button = AnimatedScale(
      duration: duration,
      scale: scale,
      curve: Curves.easeInOut,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? colorScheme.surfaceContainerHighest : null,
          borderRadius: BorderRadius.circular(tokens.pillRadius),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: shadows,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Icon(
              _buildIcon(),
              color: gradient == null
                  ? colorScheme.onSurfaceVariant
                  : Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.label,
                style: widget.textStyle.copyWith(
                  color: gradient == null
                      ? colorScheme.onSurface
                      : Colors.white,
                  fontWeight: widget.selected || widget.correct
                      ? FontWeight.w600
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Widget content = widget.shake && !widget.reduceMotion
        ? ShakeEffect(
            shake: true,
            duration: const Duration(milliseconds: 220),
            child: button,
          )
        : button;

    return Semantics(
      button: true,
      label: widget.label,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Opacity(
          opacity: _isInteractive ? 1 : 0.7,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(tokens.pillRadius),
              onTap: widget.onTap,
              onHighlightChanged: _updatePressed,
              splashColor: Colors.white24,
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  bool get _isInteractive => widget.onTap != null;
}
