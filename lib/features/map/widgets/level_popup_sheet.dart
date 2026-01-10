import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_button.dart';
import 'package:bioquest/shared/ui/star_row.dart';

class LevelPopupSheet extends StatelessWidget {
  const LevelPopupSheet({
    super.key,
    required this.station,
    required this.bestPercent,
    required this.bestStars,
    required this.onStart,
  });

  final Station station;
  final double bestPercent;
  final int bestStars;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final passPercent = station.passPercent.toStringAsFixed(0);
    final bestPercentLabel = bestPercent.toStringAsFixed(0);

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        decoration: BoxDecoration(
          gradient: AppTheme.stationCardGradient,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          border: Border.all(color: Colors.white24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white54,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              station.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                BioBadge(
                  label: 'Questions',
                  value: '${station.questionCount}',
                  icon: Icons.help_outline,
                  gradient: AppTheme.worldInfoGradient,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                BioBadge(
                  label: 'Pass',
                  value: '$passPercent%',
                  icon: Icons.flag,
                  gradient: AppTheme.unlockedStationGradient,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Best score',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                Text(
                  '$bestPercentLabel%',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Best stars',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(width: 12),
                StarRow(count: bestStars, size: 16, spacing: 6),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                BioBadge(
                  label: station.isCheckpoint ? 'Checkpoint' : 'Station',
                  icon: Icons.track_changes,
                  gradient: AppTheme.worldInfoGradient,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
                if (station.isBoss)
                  const BioBadge(
                    label: 'Boss',
                    icon: Icons.local_fire_department,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: CandyButton(
                label: 'Start',
                icon: Icons.play_arrow,
                onPressed: onStart,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 32,
                ),
                gradient: AppTheme.candyPulseGradient,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
