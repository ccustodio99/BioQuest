import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_button.dart';

enum BubblePointerDirection { down, up, left, right }

class LevelPopupBubble extends StatelessWidget {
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
    this.minWidth = 170,
    this.maxWidth = 250,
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<BioCandyTokens>() ?? AppTheme.bioCandyTokens;
    final passPercent = station.passPercent.toStringAsFixed(0);
    final bestPercentLabel = bestPercent.toStringAsFixed(0);
    final showBestScore = bestPercent > 0;
    final showBestStars = bestStars > 0;
    final hasProgress = showBestScore || showBestStars;
    final headerLabel = station.isBoss
        ? 'Boss'
        : station.isCheckpoint
        ? 'Checkpoint'
        : 'Station';
    final surfaceColor = AppTheme.stationCardGradient.colors.first;

    Widget card = Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        gradient: AppTheme.stationCardGradient,
        borderRadius: BorderRadius.circular(tokens.cardRadius + 4),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(-2, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeaderChip(label: headerLabel),
          const SizedBox(height: 6),
          Text(
            station.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              BioBadge(
                label: 'Questions',
                value: '${station.questionCount}',
                icon: Icons.bubble_chart,
                gradient: AppTheme.worldInfoGradient,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
              ),
              BioBadge(
                label: 'Pass',
                value: '$passPercent%',
                icon: Icons.biotech,
                gradient: AppTheme.unlockedStationGradient,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (hasProgress)
            _ProgressHighlights(
              bestPercentLabel: bestPercentLabel,
              bestStars: bestStars,
              showBestScore: showBestScore,
              showBestStars: showBestStars,
            )
          else
            const _NewStateBanner(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: CandyButton(
              label: 'Start',
              icon: Icons.play_arrow,
              onPressed: onStart,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              gradient: AppTheme.candyPulseGradient,
            ),
          ),
          if (onDetails != null) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: onDetails,
              child: Text(
                'Details',
                style: theme.textTheme.bodySmall?.copyWith(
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
      constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
      child: card,
    );

    if (!showPointer) {
      return card;
    }

    return _PointerLayout(
      direction: pointerDirection,
      pointerOffset: pointerOffset,
      pointerColor: surfaceColor,
      child: card,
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
        if (showBestStars) _StatBlock(value: '$bestStars★', label: 'Stars'),
      ],
    );
  }
}

class _NewStateBanner extends StatelessWidget {
  const _NewStateBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: AppTheme.candyPulseGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bubble_chart, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Column(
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
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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
          style: theme.textTheme.headlineSmall?.copyWith(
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
