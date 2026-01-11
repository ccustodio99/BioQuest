import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';

enum BubblePointerDirection { down, up, left, right }

class LevelPopupBubble extends StatefulWidget {
  const LevelPopupBubble({
    super.key,
    required this.station,
    required this.bestPercent,
    required this.bestStars,
    required this.onStart,
    this.onDetails,
    this.showPointer = true,
    this.pointerDirection = BubblePointerDirection.down,
    this.pointerOffset = Offset.zero,
    this.minWidth = 160,
    this.maxWidth = 230,
  });

  final Station station;
  final double bestPercent;
  final int bestStars;
  final VoidCallback onStart;
  final VoidCallback? onDetails;
  final bool showPointer;
  final BubblePointerDirection pointerDirection;
  final Offset pointerOffset;
  final double minWidth;
  final double maxWidth;

  @override
  State<LevelPopupBubble> createState() => _LevelPopupBubbleState();
}

class _LevelPopupBubbleState extends State<LevelPopupBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<BioCandyTokens>() ?? AppTheme.bioCandyTokens;
    final passPercent = widget.station.passPercent.toStringAsFixed(0);
    final bestPercentLabel = widget.bestPercent.toStringAsFixed(0);
    final showBestScore = widget.bestPercent > 0;
    final showBestStars = widget.bestStars > 0;
    final hasProgress = showBestScore || showBestStars;
    final headerLabel = widget.station.isBoss
        ? 'Boss'
        : widget.station.isCheckpoint
        ? 'Checkpoint'
        : 'Station';
    final surfaceColor = _gradientBaseColor(
      tokens.panelGradient,
      theme.colorScheme.surface,
    );

    Widget card = BioCandyPanel(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      radius: tokens.panelRadius,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeaderChip(label: headerLabel),
          const SizedBox(height: 6),
          Text(
            widget.station.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              BioBadge(
                label: 'Questions',
                value: '${widget.station.questionCount}',
                icon: Icons.bubble_chart,
                gradient: AppTheme.worldInfoGradient,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              BioBadge(
                label: 'Pass',
                value: '$passPercent%',
                icon: Icons.biotech,
                gradient: AppTheme.unlockedStationGradient,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasProgress)
            _ProgressHighlights(
              bestPercentLabel: bestPercentLabel,
              bestStars: widget.bestStars,
              showBestScore: showBestScore,
              showBestStars: showBestStars,
            )
          else
            const _NewStateBanner(),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CandyPillButton(
              label: 'Start',
              icon: Icons.play_arrow,
              onPressed: widget.onStart,
              minHeight: 46,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
            ),
          ),
          if (widget.onDetails != null) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: widget.onDetails,
              child: Text(
                'Details',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    card = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.minWidth,
        maxWidth: widget.maxWidth,
      ),
      child: card,
    );

    Widget bubble = card;
    if (widget.showPointer) {
      bubble = _PointerLayout(
        direction: widget.pointerDirection,
        pointerOffset: widget.pointerOffset,
        pointerColor: surfaceColor,
        child: card,
      );
    }

    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(scale: _scale, child: bubble),
    );
  }
}

class _PointerLayout extends StatelessWidget {
  const _PointerLayout({
    required this.direction,
    required this.pointerOffset,
    required this.pointerColor,
    required this.child,
  });

  final BubblePointerDirection direction;
  final Offset pointerOffset;
  final Color pointerColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pointer = _Pointer(
      direction: direction,
      offset: pointerOffset,
      color: pointerColor,
    );

    switch (direction) {
      case BubblePointerDirection.down:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [child, pointer],
        );
      case BubblePointerDirection.up:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [pointer, child],
        );
      case BubblePointerDirection.left:
        return Row(mainAxisSize: MainAxisSize.min, children: [pointer, child]);
      case BubblePointerDirection.right:
        return Row(mainAxisSize: MainAxisSize.min, children: [child, pointer]);
    }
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

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white70,
          letterSpacing: 0.4,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ProgressHighlights extends StatelessWidget {
  const _ProgressHighlights({
    required this.bestPercentLabel,
    required this.bestStars,
    required this.showBestScore,
    required this.showBestStars,
  });

  final String bestPercentLabel;
  final int bestStars;
  final bool showBestScore;
  final bool showBestStars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showBestScore)
          _StatBlock(value: '$bestPercentLabel%', label: 'Best'),
        if (showBestScore && showBestStars) const SizedBox(width: 12),
        if (showBestStars) _StatBlock(value: '$bestStars/3', label: 'Stars'),
      ],
    );
  }
}

class _NewStateBanner extends StatelessWidget {
  const _NewStateBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<BioCandyTokens>() ?? AppTheme.bioCandyTokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: tokens.primaryCtaGradient,
        borderRadius: BorderRadius.circular(tokens.chipRadius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        boxShadow: [tokens.softShadow],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bubble_chart, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'New',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'No best yet',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white70,
            letterSpacing: 0.3,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Pointer extends StatelessWidget {
  const _Pointer({
    required this.direction,
    required this.offset,
    required this.color,
  });

  final BubblePointerDirection direction;
  final Offset offset;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pointerSize =
        direction == BubblePointerDirection.left ||
            direction == BubblePointerDirection.right
        ? const Size(10, 20)
        : const Size(20, 10);
    final pointer = CustomPaint(
      size: pointerSize,
      painter: _BubblePointerPainter(
        direction: direction,
        color: color,
        shadowColor: Colors.black.withValues(alpha: 0.22),
      ),
    );

    return Transform.translate(offset: offset, child: pointer);
  }
}

class _BubblePointerPainter extends CustomPainter {
  const _BubblePointerPainter({
    required this.direction,
    required this.color,
    required this.shadowColor,
  });

  final BubblePointerDirection direction;
  final Color color;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    switch (direction) {
      case BubblePointerDirection.down:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width / 2, size.height)
          ..lineTo(size.width, 0)
          ..close();
      case BubblePointerDirection.up:
        path
          ..moveTo(0, size.height)
          ..lineTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..close();
      case BubblePointerDirection.left:
        path
          ..moveTo(size.width, 0)
          ..lineTo(0, size.height / 2)
          ..lineTo(size.width, size.height)
          ..close();
      case BubblePointerDirection.right:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, size.height / 2)
          ..lineTo(0, size.height)
          ..close();
    }
    canvas.drawShadow(path, shadowColor, 2, true);
    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) {
    return oldDelegate.direction != direction ||
        oldDelegate.color != color ||
        oldDelegate.shadowColor != shadowColor;
  }
}
