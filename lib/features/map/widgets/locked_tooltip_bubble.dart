import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class LockedTooltipBubble extends StatefulWidget {
  const LockedTooltipBubble({
    super.key,
    required this.message,
    this.onDismissed,
    this.displayDuration = const Duration(milliseconds: 1200),
  });

  final String message;
  final VoidCallback? onDismissed;
  final Duration displayDuration;

  @override
  State<LockedTooltipBubble> createState() => _LockedTooltipBubbleState();
}

class _LockedTooltipBubbleState extends State<LockedTooltipBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.displayDuration,
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
    ]).animate(_controller);
    _controller.addStatusListener(_handleStatus);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onDismissed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<BioCandyTokens>() ?? AppTheme.bioCandyTokens;
    final bubbleGradient = tokens.panelGradient;
    final pointerColor = _gradientBaseColor(
      bubbleGradient,
      theme.colorScheme.surface,
    );
    final borderColor = Colors.white.withValues(alpha: 0.18);
    final shadowColor = tokens.softShadow.color;

    return FadeTransition(
      opacity: _opacity,
      child: GestureDetector(
        onTap: widget.onDismissed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: bubbleGradient,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                border: Border.all(color: borderColor, width: 1),
                boxShadow: [tokens.softShadow],
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140, maxWidth: 220),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -1),
              child: CustomPaint(
                size: const Size(18, 10),
                painter: _BubblePointerPainter(
                  color: pointerColor,
                  shadowColor: shadowColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _gradientBaseColor(Gradient gradient, Color fallback) {
  if (gradient is LinearGradient && gradient.colors.isNotEmpty) {
    return gradient.colors.first;
  }
  if (gradient is RadialGradient && gradient.colors.isNotEmpty) {
    return gradient.colors.first;
  }
  if (gradient is SweepGradient && gradient.colors.isNotEmpty) {
    return gradient.colors.first;
  }
  return fallback;
}

class _BubblePointerPainter extends CustomPainter {
  const _BubblePointerPainter({required this.color, required this.shadowColor});

  final Color color;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawShadow(path, shadowColor, 2, true);
    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.shadowColor != shadowColor;
  }
}
