import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';

const _worldIndexAsset = 'assets/content/worlds.json';

final contentRepositoryProvider = Provider<ContentRepository>(
  (_) => ContentRepository(),
);

final worldIndexProvider = FutureProvider<WorldIndex>((ref) {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.loadWorldIndex(_worldIndexAsset);
});

final selectedWorldIdProvider = StateProvider<String?>((ref) => null);

final currentWorldSummaryProvider = Provider<WorldSummary?>((ref) {
  final index = ref.watch(worldIndexProvider).asData?.value;
  if (index == null || index.worlds.isEmpty) {
    return null;
  }

  final selectedWorldId = ref.watch(selectedWorldIdProvider);
  if (selectedWorldId == null) {
    return index.worlds.first;
  }

  return index.worlds.firstWhere(
    (world) => world.worldId == selectedWorldId,
    orElse: () => index.worlds.first,
  );
});

final worldProvider = FutureProvider<World>((ref) {
  final repository = ref.watch(contentRepositoryProvider);
  final summary = ref.watch(currentWorldSummaryProvider);
  if (summary == null) {
    throw ContentValidationException('No worlds are available to load.');
  }
  return repository.loadWorld(summary.assetPath);
});
