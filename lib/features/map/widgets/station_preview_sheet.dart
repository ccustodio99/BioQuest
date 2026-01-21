import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/shared/ui/star_row.dart';
import 'package:bioquest/shared/widgets/tilt_surface.dart';
import 'package:bioquest/widgets/micro_lesson_card.dart';

class StationPreviewSheet extends StatelessWidget {
  const StationPreviewSheet({
    super.key,
    required this.world,
    required this.station,
    required this.progress,
    required this.zoneLabel,
    required this.onStart,
  });

  final World world;
  final Station station;
  final ProgressState progress;
  final String zoneLabel;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isStationUnlocked(world, station);
    final record = progress.progressFor(world.worldId, station.id);
    final bestStars = record?.bestStars ?? 0;
    final bestPercent = record?.bestPercent ?? 0.0;
    final hasProgress = bestStars > 0 || bestPercent > 0;
    final requirementMessage = _lockedRequirementMessage();
    final safeBottom = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + safeBottom),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: _GlassSheet(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeaderRow(
                      station: station,
                      zoneLabel: zoneLabel,
                      onClose: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 16),
                    MicroLessonCard(microLesson: station.microLesson),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: BioBadge(
                            label: 'Questions',
                            value: '${station.questionCount}',
                            icon: Icons.bubble_chart,
                            gradient: AppTheme.worldInfoGradient,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BioBadge(
                            label: 'Pass',
                            value: '${station.passPercent.toStringAsFixed(0)}%',
                            icon: Icons.biotech,
                            gradient: AppTheme.unlockedStationGradient,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (hasProgress) ...[
                      _BestProgressRow(
                        bestStars: bestStars,
                        bestPercent: bestPercent,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (!unlocked && requirementMessage != null) ...[
                      _LockedRequirementBanner(message: requirementMessage),
                      const SizedBox(height: 16),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: CandyPillButton(
                        label: 'Start',
                        icon: Icons.play_arrow,
                        onPressed: unlocked
                            ? () {
                                Navigator.of(context).pop();
                                onStart();
                              }
                            : null,
                        minHeight: 48,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _lockedRequirementMessage() {
    final index = world.stations.indexWhere((entry) => entry.id == station.id);
    if (index <= 0) {
      return 'This station is locked for now.';
    }
    final previous = world.stations[index - 1];
    return 'Conquer the ${previous.title} challenge with at least ${previous.passPercent.toStringAsFixed(0)}% to unlock this station.';
  }
}

class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.18),
            Colors.white.withValues(alpha: 0.04),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        boxShadow: [tokens.softShadow, tokens.glowShadow],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(28), child: child),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.station,
    required this.zoneLabel,
    required this.onClose,
  });

  final Station station;
  final String zoneLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _StationIcon(station: station),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                station.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                zoneLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        InkResponse(
          onTap: onClose,
          radius: 24,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: const Icon(Icons.close, color: Colors.white70, size: 18),
          ),
        ),
      ],
    );
  }
}

class _StationIcon extends StatelessWidget {
  const _StationIcon({required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final asset = station.stationHeroAsset ?? station.stationSpriteAsset;
    final icon = station.isBoss ? Icons.bug_report : Icons.biotech;

    return TiltSurface(
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          gradient: AppTheme.unlockedStationGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.6),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: asset == null
            ? Icon(icon, color: Colors.white, size: 26)
            : ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(icon, color: Colors.white70),
                ),
              ),
      ),
    );
  }
}

class _BestProgressRow extends StatelessWidget {
  const _BestProgressRow({required this.bestStars, required this.bestPercent});

  final int bestStars;
  final double bestPercent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        StarRow(count: bestStars, size: 14, spacing: 4),
        const SizedBox(width: 10),
        Text(
          'Best ${bestPercent.toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LockedRequirementBanner extends StatelessWidget {
  const _LockedRequirementBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.redAccent.withOpacity(0.24),
            Colors.redAccent.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withOpacity(0.7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
