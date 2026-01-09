import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';

class WorldSelectScreen extends ConsumerWidget {
  const WorldSelectScreen({super.key});

  static const routeName = '/worlds';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldIndex = ref.watch(worldIndexProvider);
    final selectedWorldId = ref.watch(selectedWorldIdProvider).asData?.value;
    final unlocks = ref.watch(worldUnlockProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Select World')),
      body: CandyBackground(
        child: SafeArea(
          child: worldIndex.when(
            data: (index) => unlocks.when(
              data: (unlockMap) => _WorldList(
                worlds: index.worlds,
                selectedWorldId: selectedWorldId,
                unlockMap: unlockMap,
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
    required this.onSelect,
  });

  final List<WorldSummary> worlds;
  final String? selectedWorldId;
  final Map<String, bool> unlockMap;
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
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24),
          ),
          child: ListTile(
            title: Text(
              world.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              unlocked
                  ? world.subtitle
                  : 'Complete the previous world to unlock.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: unlocked ? Colors.white70 : Colors.white54,
              ),
            ),
            trailing: selected
                ? const Icon(Icons.check, color: Colors.white)
                : unlocked
                ? null
                : const Icon(Icons.lock, color: Colors.white70),
            enabled: unlocked,
            onTap: unlocked ? () => onSelect(world.worldId) : null,
          ),
        );
      },
    );
  }
}
