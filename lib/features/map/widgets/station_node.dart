import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_card.dart';

class StationNode extends StatelessWidget {
  const StationNode({
    super.key,
    required this.station,
    required this.unlocked,
    required this.onTap,
    required this.bestPercent,
    this.highlighted = false,
    this.cardWidth,
  });

  final Station station;
  final bool unlocked;
  final VoidCallback onTap;
  final double bestPercent;
  final bool highlighted;
  final double? cardWidth;

  @override
  Widget build(BuildContext context) {
    final gradient = unlocked
        ? AppTheme.stationCardGradient
        : AppTheme.lockedStationGradient;
    final progressValue = (bestPercent / 100).clamp(0.0, 1.0);
    final passed = bestPercent >= station.passPercent;

    return CandyCard(
      width: cardWidth ?? 320,
      gradient: gradient,
      highlighted: highlighted,
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBubble(
                icon: station.isBoss
                    ? Icons.biotech
                    : station.isCheckpoint
                    ? Icons.science
                    : Icons.bubble_chart,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.title,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Questions ${station.questionCount} | Pass ${station.passPercent.toStringAsFixed(0)}%',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Icon(
                unlocked ? Icons.signal_cellular_alt : Icons.lock,
                color: Colors.white70,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: Colors.white12,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                'Best ${bestPercent.toStringAsFixed(0)}%',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
              BioBadge(
                label: passed ? 'Mastered' : 'Pass target',
                icon: Icons.biotech,
                value: '${station.passPercent.toStringAsFixed(0)}%',
                inverse: !passed,
                gradient: AppTheme.worldInfoGradient,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              BioBadge(
                label: station.isCheckpoint ? 'Checkpoint' : 'Station',
                icon: Icons.bubble_chart,
                gradient: AppTheme.worldInfoGradient,
              ),
              if (station.isBoss)
                const BioBadge(
                  label: 'Boss',
                  icon: Icons.local_fire_department,
                ),
              BioBadge(
                label: unlocked ? 'Unlocked' : 'Locked',
                icon: unlocked ? Icons.lock_open : Icons.lock,
                gradient: unlocked
                    ? AppTheme.unlockedStationGradient
                    : AppTheme.lockedStationGradient,
                inverse: !unlocked,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.worldInfoGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}
