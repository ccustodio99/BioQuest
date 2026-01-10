import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/candy_chip.dart';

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
      appBar: AppBar(title: const Text('Select World')),
      body: CandyBackground(
        child: SafeArea(
          child: worldIndex.when(
            data: (index) => unlocks.when(
              data: (unlockMap) => progressSummary.when(
                data: (progressMap) => _WorldList(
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
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Unable to load world progress: $error',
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
                    'Unable to determine world access: $error',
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
                  'Unable to load worlds: $error',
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

class _WorldList extends StatelessWidget {
  const _WorldList({
    required this.worlds,
    required this.selectedWorldId,
    required this.unlockMap,
    required this.progressSummary,
    required this.onSelect,
  });

  final List<WorldSummary> worlds;
  final String? selectedWorldId;
  final Map<String, bool> unlockMap;
  final Map<String, WorldProgressSummary> progressSummary;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    if (worlds.isEmpty) {
      return const Center(child: Text('No worlds available yet.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 22),
      itemCount: worlds.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final world = worlds[index];
        final selected = world.worldId == selectedWorldId;
        final unlocked = unlockMap[world.worldId] ?? false;
        final summary =
            progressSummary[world.worldId] ??
            const WorldProgressSummary(
              stationsCleared: 0,
              stationCount: 0,
              starsEarned: 0,
              maxStars: 0,
            );
        final theme = Theme.of(context);
        final tokens =
            Theme.of(context).extension<BioCandyTokens>() ??
            AppTheme.bioCandyTokens;
        return BioCandyPanel(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(tokens.panelRadius),
              onTap: unlocked ? () => onSelect(world.worldId) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            world.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!unlocked)
                          const CandyChip(
                            label: 'Locked',
                            icon: Icons.lock_rounded,
                            inverse: true,
                          )
                        else if (selected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      unlocked
                          ? world.subtitle
                          : 'Complete the previous world to unlock.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: unlocked ? Colors.white70 : Colors.white54,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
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
                              '${summary.stationsCleared}/${summary.stationCount} stations cleared',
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
                              '${summary.starsEarned}/${summary.maxStars} stars',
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
      },
    );
  }
}
