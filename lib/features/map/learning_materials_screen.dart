import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/candy_chip.dart';

class LearningMaterialsScreen extends ConsumerWidget {
  const LearningMaterialsScreen({super.key});

  static const routeName = '/learning_materials';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Learning Materials')),
      body: CandyBackground(
        child: SafeArea(
          child: worldAsync.when(
            data: (world) => progressAsync.when(
              data: (progress) =>
                  _LearningMaterialsList(world: world, progress: progress),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Unable to load progress: $error',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ),
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Unable to load content: $error',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LearningMaterialsList extends StatelessWidget {
  const _LearningMaterialsList({required this.world, required this.progress});

  final World world;
  final ProgressState progress;

  @override
  Widget build(BuildContext context) {
    if (world.stations.isEmpty) {
      return const Center(
        child: Text(
          'No learning materials available yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemCount: world.stations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final station = world.stations[index];
        final progressRecord = progress.progressFor(world.worldId, station.id);
        final bestPercent = progressRecord?.bestPercent ?? 0.0;
        final bestStars = progressRecord?.bestStars ?? 0;
        final unlocked = progress.isStationUnlocked(world, station);
        return _MaterialLessonCard(
          station: station,
          unlocked: unlocked,
          bestPercent: bestPercent,
          bestStars: bestStars,
        );
      },
    );
  }
}

class _MaterialLessonCard extends StatelessWidget {
  const _MaterialLessonCard({
    required this.station,
    required this.unlocked,
    required this.bestPercent,
    required this.bestStars,
  });

  final Station station;
  final bool unlocked;
  final double bestPercent;
  final int bestStars;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final microLesson = station.microLesson;
    final bulletPreview = microLesson.bullets.take(3).toList(growable: false);
    final remaining = microLesson.bullets.length - bulletPreview.length;

    return BioCandyPanel(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.panelRadius),
          onTap: unlocked
              ? () => Navigator.of(context).pushNamed(
                  StationPreviewScreen.routeName,
                  arguments: station.id,
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                            microLesson.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (microLesson.imageAsset != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            microLesson.imageAsset!,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.high,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    CandyChip(
                      label: unlocked ? 'Unlocked' : 'Locked',
                      icon: unlocked ? Icons.lock_open : Icons.lock_rounded,
                      inverse: !unlocked,
                    ),
                    const SizedBox(width: 8),
                    BioBadge(
                      label: 'Pass',
                      value: '${station.passPercent.toStringAsFixed(0)}%',
                      icon: Icons.biotech,
                      gradient: AppTheme.unlockedStationGradient,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: bulletPreview
                      .map(
                        (bullet) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.circle,
                                size: 6,
                                color: Colors.white54,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  bullet,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
                if (remaining > 0)
                  Text(
                    '+ $remaining more item${remaining == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white54,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.flag_rounded,
                          size: 18,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${station.questionCount} questions',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          bestStars > 0
                              ? '$bestStars stars'
                              : '${bestPercent.toStringAsFixed(0)}% best',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
