import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/ui/glossy_overlay.dart';

class WorldMapHeaderHud extends StatelessWidget {
  const WorldMapHeaderHud({
    super.key,
    required this.title,
    required this.subtitle,
    required this.progressRatio,
    required this.totalStars,
    required this.maxStars,
    required this.completedCount,
    required this.totalStations,
    required this.currentZoneLabel,
    required this.zoneColor,
    required this.onOpenWorlds,
    required this.onOpenDailyChallenge,
    required this.onOpenLearningMaterials,
    required this.onOpenSettings,
  });

  final String title;
  final String subtitle;
  final double progressRatio;
  final int totalStars;
  final int maxStars;
  final int completedCount;
  final int totalStations;
  final String currentZoneLabel;
  final Color zoneColor;
  final VoidCallback onOpenWorlds;
  final VoidCallback onOpenDailyChallenge;
  final VoidCallback onOpenLearningMaterials;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 360;
        final statSize = isNarrow ? 72.0 : 82.0;
        final actionSize = isNarrow ? 40.0 : 44.0;
        final actionIconSize = isNarrow ? 20.0 : 22.0;
        Widget wrapPanel(Widget content) {
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: BioCandyPanel(
                  padding: EdgeInsets.zero,
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: content,
              ),
            ],
          );
        }

        final actions = [
          CandyIconButton(
            icon: Icons.public,
            tooltip: 'Select world',
            gradient: AppTheme.unlockedStationGradient,
            onPressed: onOpenWorlds,
            size: actionSize,
            iconSize: actionIconSize,
          ),
          CandyIconButton(
            icon: Icons.local_fire_department,
            tooltip: 'Daily challenge',
            gradient: AppTheme.worldInfoGradient,
            showBadge: true,
            onPressed: onOpenDailyChallenge,
            size: actionSize,
            iconSize: actionIconSize,
          ),
          CandyIconButton(
            icon: Icons.menu_book,
            tooltip: 'Learning materials',
            gradient: AppTheme.primaryCtaGradient,
            onPressed: onOpenLearningMaterials,
            size: actionSize,
            iconSize: actionIconSize,
          ),
          CandyIconButton(
            icon: Icons.settings,
            tooltip: 'Settings',
            gradient: AppTheme.stationCardGradient,
            onPressed: onOpenSettings,
            size: actionSize,
            iconSize: actionIconSize,
          ),
        ];
        final actionsRow = Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          runAlignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: actions,
        );

        final statsRow = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            WorldMapStatCard(
              size: statSize,
              label: 'Stars',
              value: totalStars.toString(),
              helper: '$totalStars/$maxStars',
              accent: const Color(0xFFFFD770),
              asset: 'assets/sprites/unit_metabolism/atp_token_gem.png',
            ),
            const SizedBox(width: 10),
            WorldMapStatCard(
              size: statSize,
              label: 'Stations',
              value: completedCount.toString(),
              helper: '$completedCount/$totalStations',
              accent: const Color(0xFF7CF3D8),
              asset:
                  'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
            ),
          ],
        );

        final zoneBadge = BioBadge(
          label: 'Current Zone',
          value: currentZoneLabel,
          icon: Icons.map_outlined,
          gradient: LinearGradient(
            colors: [
              zoneColor.withValues(alpha: 0.7),
              zoneColor.withValues(alpha: 0.3),
            ],
          ),
        );
        final progressBadge = BioBadge(
          label: 'Progress',
          value: '${(progressRatio * 100).round()}%',
          icon: Icons.auto_graph,
          gradient: AppTheme.worldInfoGradient,
        );
        final badgeColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [zoneBadge, const SizedBox(height: 6), progressBadge],
        );

        if (isNarrow) {
          return wrapPanel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WorldMapProgressBar(value: progressRatio),
                const SizedBox(height: 12),
                _TitleBlock(title: title, subtitle: subtitle),
                const SizedBox(height: 8),
                badgeColumn,
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: actionsRow),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerRight, child: statsRow),
              ],
            ),
          );
        }

        final statsColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [actionsRow, const SizedBox(height: 10), statsRow],
        );

        return wrapPanel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WorldMapProgressBar(value: progressRatio),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TitleBlock(title: title, subtitle: subtitle),
                        const SizedBox(height: 8),
                        badgeColumn,
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  statsColumn,
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class WorldMapProgressBar extends StatelessWidget {
  const WorldMapProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    const progressGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Color(0xFFFF8BD3),
        Color(0xFF9F82FF),
        Color(0xFF6BD9FF),
        Color(0xFF7CF3D8),
      ],
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: clamped),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, progress, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: child,
            );
          },
          child: const DecoratedBox(
            decoration: BoxDecoration(gradient: progressGradient),
          ),
        ),
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const titleGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF8BD3), Color(0xFF9F82FF), Color(0xFF6BD9FF)],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => titleGradient.createShader(bounds),
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              shadows: [
                Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 14),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.75),
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class WorldMapStatCard extends StatelessWidget {
  const WorldMapStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.asset,
    required this.accent,
    this.size,
    this.helper,
  });

  final String label;
  final String value;
  final String asset;
  final Color accent;
  final double? size;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? 82.0;
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Colors.white70,
      letterSpacing: 0.3,
      fontWeight: FontWeight.w600,
    );
    final helperStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Colors.white70,
      fontWeight: FontWeight.w600,
    );

    return Container(
      width: resolvedSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        boxShadow: [tokens.softShadow, tokens.glowShadow],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: resolvedSize * 0.46,
                      height: resolvedSize * 0.46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.18),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                      ),
                    ),
                    Image.asset(
                      asset,
                      width: resolvedSize * 0.36,
                      height: resolvedSize * 0.36,
                      fit: BoxFit.contain,
                      color: accent.withValues(alpha: 0.95),
                      colorBlendMode: BlendMode.screen,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.auto_awesome,
                        color: accent,
                        size: resolvedSize * 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
                if (helper != null) ...[
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      helper!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: helperStyle,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: labelStyle,
                  ),
                ),
              ],
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: GlossyOverlay(widthFactor: 0.9, heightFactor: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
