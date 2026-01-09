import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';

class WorldSelectScreen extends ConsumerWidget {
  const WorldSelectScreen({super.key});

  static const routeName = '/worlds';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldIndex = ref.watch(worldIndexProvider);
    final selectedWorldId = ref.watch(selectedWorldIdProvider);
    final unlocks = ref.watch(worldUnlockProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select World')),
      body: worldIndex.when(
        data: (index) => unlocks.when(
          data: (unlockMap) => _WorldList(
            worlds: index.worlds,
            selectedWorldId: selectedWorldId,
            unlockMap: unlockMap,
            onSelect: (worldId) {
              ref.read(selectedWorldIdProvider.notifier).selectWorld(worldId);
              Navigator.of(context).pop();
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Unable to determine world access: $error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Unable to load worlds: $error',
              textAlign: TextAlign.center,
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
      itemCount: worlds.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final world = worlds[index];
        final selected = world.worldId == selectedWorldId;
        final unlocked = unlockMap[world.worldId] ?? false;
        return ListTile(
          title: Text(world.title),
          subtitle: Text(
            unlocked
                ? world.subtitle
                : 'Complete the previous world to unlock.',
          ),
          trailing: selected
              ? const Icon(Icons.check)
              : unlocked
              ? null
              : const Icon(Icons.lock),
          enabled: unlocked,
          onTap: unlocked ? () => onSelect(world.worldId) : null,
        );
      },
    );
  }
}
