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

    return Scaffold(
      appBar: AppBar(title: const Text('Select World')),
      body: worldIndex.when(
        data: (index) => _WorldList(
          worlds: index.worlds,
          selectedWorldId: selectedWorldId,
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
    required this.onSelect,
  });

  final List<WorldSummary> worlds;
  final String? selectedWorldId;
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
        return ListTile(
          title: Text(world.title),
          subtitle: Text(world.subtitle),
          trailing: selected ? const Icon(Icons.check) : null,
          onTap: () => onSelect(world.worldId),
        );
      },
    );
  }
}
