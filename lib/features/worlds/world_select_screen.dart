import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/widgets/world_map_header_hud.dart';
import 'package:bioquest/features/map/world_map_theme.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/widgets/background_scrim.dart';
import 'package:bioquest/shared/widgets/candy_chip.dart';
import 'package:bioquest/shared/widgets/candy_background.dart'
    show PositionedCandySpark, PositionedGlowingOrb;

const _emptyWorldProgress = WorldProgressSummary(
  stationsCleared: 0,
  stationCount: 0,
  starsEarned: 0,
  maxStars: 0,
);

class WorldSelectScreen extends ConsumerWidget {
  const WorldSelectScreen({super.key});

  static const routeName = '/worlds';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldIndex = ref.watch(worldIndexProvider);
    final selectedWorldId = ref.watch(selectedWorldIdProvider).asData?.value;
    final unlocks = ref.watch(worldUnlockProvider);
    final progressSummary = ref.watch(worldProgressSummaryProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: BackgroundScrim(
        gradient: worldMapBackgroundGradient,
        backgroundOpacity: 0.0,
        scrimOpacity: 0.42,
        vignetteOpacity: 0.52,
        decorations: const _WorldSelectDecorations(),
        child: SafeArea(
          child: worldIndex.when(
            data: (index) => unlocks.when(
              data: (unlockMap) => progressSummary.when(
                data: (progressMap) => _WorldSelectionContent(
                  worlds: index.worlds,
                  selectedWorldId: selectedWorldId,
                  unlockMap: unlockMap,
                  progressSummary: progressMap,
                  onSelect: (worldId) {
                    ref
                        .read(selectedWorldIdProvider.notifier)
                        .selectWorld(worldId);
                    Navigator.of(context).pop();
                  },
                  onBack: () => Navigator.of(context).pop(),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (error, _) => _SelectWorldError(
                  message: 'Unable to load world progress: $error',
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (error, _) => _SelectWorldError(
                message: 'Unable to determine world access: $error',
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) =>
                _SelectWorldError(message: 'Unable to load worlds: $error'),
          ),
        ),
      ),
    );
  }
}

class _SelectWorldError extends StatelessWidget {
  const _SelectWorldError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ),
    );
  }
}

class _WorldSelectionContent extends StatelessWidget {
  const _WorldSelectionContent({
    required this.worlds,
    required this.selectedWorldId,
    required this.unlockMap,
    required this.progressSummary,
    required this.onSelect,
    required this.onBack,
  });

  final List<WorldSummary> worlds;
  final String? selectedWorldId;
  final Map<String, bool> unlockMap;
  final Map<String, WorldProgressSummary> progressSummary;
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    if (worlds.isEmpty) {
      return const Center(child: Text('No worlds available yet.'));
    }

    final totalStations = worlds.fold<int>(
      0,
      (sum, world) => sum + (progressSummary[world.worldId]?.stationCount ?? 0),
    );
    final clearedStations = worlds.fold<int>(
      0,
      (sum, world) =>
          sum + (progressSummary[world.worldId]?.stationsCleared ?? 0),
    );
    final totalStars = worlds.fold<int>(
      0,
      (sum, world) => sum + (progressSummary[world.worldId]?.starsEarned ?? 0),
    );
    final maxStars = worlds.fold<int>(
      0,
      (sum, world) => sum + (progressSummary[world.worldId]?.maxStars ?? 0),
    );

    final completionRatio = totalStations == 0
        ? 0.0
        : clearedStations / totalStations;

    final unlockedWorlds = worlds
        .where((world) => unlockMap[world.worldId] == true)
        .length;
    final completedWorlds = worlds.where((world) {
      final summary = progressSummary[world.worldId] ?? _emptyWorldProgress;
      return summary.stationCount > 0
          ? summary.stationsCleared >= summary.stationCount
          : false;
    }).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _WorldSelectHeader(
            completionRatio: completionRatio.clamp(0.0, 1.0),
            totalStars: totalStars,
            maxStars: maxStars,
            unlockedWorlds: unlockedWorlds,
            totalWorlds: worlds.length,
            completedWorlds: completedWorlds,
            onBack: onBack,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 24),
            physics: const BouncingScrollPhysics(),
            itemCount: worlds.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final world = worlds[index];
              final summary =
                  progressSummary[world.worldId] ?? _emptyWorldProgress;
              final unlocked = unlockMap[world.worldId] ?? false;
              final selected = world.worldId == selectedWorldId;
              return _WorldSelectCard(
                world: world,
                summary: summary,
                unlocked: unlocked,
                selected: selected,
                onTap: onSelect,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WorldSelectHeader extends StatelessWidget {
  const _WorldSelectHeader({
    required this.completionRatio,
    required this.totalStars,
    required this.maxStars,
    required this.unlockedWorlds,
    required this.totalWorlds,
    required this.completedWorlds,
    required this.onBack,
  });

  final double completionRatio;
  final int totalStars;
  final int maxStars;
  final int unlockedWorlds;
  final int totalWorlds;
  final int completedWorlds;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completionPercent = (completionRatio * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorldMapProgressBar(value: completionRatio),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CandyIconButton(
              icon: Icons.arrow_back_ios_new,
              tooltip: 'Back to map',
              size: 40,
              onPressed: onBack,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select your world',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose your next adventure on the map.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            BioBadge(
              label: 'Unlocked',
              value: '$unlockedWorlds/$totalWorlds',
              icon: Icons.lock_open,
              gradient: AppTheme.unlockedStationGradient,
            ),
            BioBadge(
              label: 'Completion',
              value: '$completionPercent%',
              icon: Icons.auto_graph,
              gradient: AppTheme.worldInfoGradient,
            ),
            BioBadge(
              label: 'Worlds beaten',
              value: '$completedWorlds/$totalWorlds',
              icon: Icons.emoji_events,
              gradient: AppTheme.primaryCtaGradient,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            WorldMapStatCard(
              size: 70,
              label: 'Stars',
              value: totalStars.toString(),
              helper: '$totalStars/$maxStars',
              accent: const Color(0xFFFFD770),
              asset: 'assets/sprites/unit_metabolism/atp_token_gem.png',
            ),
            const SizedBox(width: 12),
            WorldMapStatCard(
              size: 70,
              label: 'Worlds',
              value: completedWorlds.toString(),
              helper: '$completedWorlds/$totalWorlds',
              accent: const Color(0xFF7CF3D8),
              asset:
                  'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
            ),
          ],
        ),
      ],
    );
  }
}

class _WorldSelectCard extends StatelessWidget {
  const _WorldSelectCard({
    required this.world,
    required this.summary,
    required this.unlocked,
    required this.selected,
    required this.onTap,
  });

  final WorldSummary world;
  final WorldProgressSummary summary;
  final bool unlocked;
  final bool selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final rawProgress = summary.stationCount > 0
        ? summary.stationsCleared / summary.stationCount
        : 0.0;
    final progressValue = rawProgress.clamp(0.0, 1.0);
    final stationLabel = summary.stationCount > 0
        ? '${summary.stationsCleared}/${summary.stationCount} stations'
        : 'No stations yet';
    final starLabel = summary.maxStars > 0
        ? '${summary.starsEarned}/${summary.maxStars} stars'
        : '${summary.starsEarned} stars';
    final progressLabel = summary.stationCount > 0
        ? '${(progressValue * 100).round()}% of stations'
        : 'Progress unavailable';

    return BioCandyPanel(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.zero,
      gradient: unlocked ? null : AppTheme.lockedStationGradient,
      borderColor: selected ? Colors.white.withOpacity(0.65) : Colors.white12,
      shadows: selected ? [tokens.glowShadow, tokens.softShadow] : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.panelRadius),
          onTap: unlocked ? () => onTap(world.worldId) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WorldSelectCover(assetPath: world.coverAsset),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              world.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (selected)
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.check_circle_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        unlocked
                            ? world.subtitle
                            : 'Complete the previous world to unlock.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: unlocked ? Colors.white70 : Colors.white54,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.flag_rounded,
                                size: 18,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                stationLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                starLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          if (!unlocked)
                            const CandyChip(
                              label: 'Locked',
                              icon: Icons.lock_rounded,
                              inverse: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      WorldMapProgressBar(value: progressValue),
                      const SizedBox(height: 6),
                      Text(
                        progressLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorldSelectCover extends StatelessWidget {
  const _WorldSelectCover({required this.assetPath});

  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.primaryCtaGradient,
        border: Border.all(color: Colors.white24, width: 1.3),
        boxShadow: [tokens.glowShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: ClipOval(
          child: assetPath != null
              ? Image.asset(
                  assetPath!,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.public, color: Colors.white60, size: 34),
                )
              : const Icon(Icons.public, color: Colors.white60, size: 34),
        ),
      ),
    );
  }
}

class _WorldSelectDecorations extends StatelessWidget {
  const _WorldSelectDecorations();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: const [
        PositionedGlowingOrb(
          alignment: Alignment(-0.85, -0.35),
          size: 140,
          color: Color(0xFFE7B4FF),
          blur: 28,
        ),
        PositionedGlowingOrb(
          alignment: Alignment(0.8, -0.6),
          size: 120,
          color: Color(0xFF6BF2CC),
          blur: 32,
        ),
        PositionedGlowingOrb(
          alignment: Alignment(0.4, 0.7),
          size: 180,
          color: Color(0xFFFFC365),
          blur: 38,
        ),
        PositionedCandySpark(
          alignment: Alignment(-0.2, -0.1),
          size: 34,
          opacity: 0.4,
        ),
        PositionedCandySpark(
          alignment: Alignment(0.6, 0.25),
          size: 26,
          opacity: 0.35,
        ),
        PositionedCandySpark(
          alignment: Alignment(0.1, 0.8),
          size: 28,
          opacity: 0.3,
        ),
      ],
    );
  }
}
