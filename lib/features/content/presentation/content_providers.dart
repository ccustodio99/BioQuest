import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

const _worldIndexAsset = 'assets/content/worlds.json';
const _learningMaterialsAsset = 'assets/content/learning_materials.json';

final contentRepositoryProvider = Provider<ContentRepository>(
  (_) => ContentRepository(),
);

final worldIndexProvider = FutureProvider<WorldIndex>((ref) {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.loadWorldIndex(_worldIndexAsset);
});

final learningMaterialsProvider = FutureProvider<List<LearningMaterial>>((ref) {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.loadLearningMaterials(_learningMaterialsAsset);
});

final worldUnlockProvider = FutureProvider<Map<String, bool>>((ref) async {
  final repository = ref.watch(contentRepositoryProvider);
  final index = await ref.watch(worldIndexProvider.future);
  final progress = await ref.watch(progressControllerProvider.future);

  final unlocks = <String, bool>{};
  World? previousWorld;

  for (final summary in index.worlds) {
    if (previousWorld == null) {
      unlocks[summary.worldId] = true;
      previousWorld = await repository.loadWorld(summary.assetPath);
      continue;
    }

    unlocks[summary.worldId] = _isWorldCompleted(progress, previousWorld);
    previousWorld = await repository.loadWorld(summary.assetPath);
  }

  return unlocks;
});

const _selectedWorldPreferenceKey = 'bioquest_selected_world_id';

final selectedWorldStoreProvider = Provider<SelectedWorldStore>(
  (_) => SelectedWorldStore(),
);

final selectedWorldIdProvider =
    AsyncNotifierProvider<SelectedWorldController, String?>(
      SelectedWorldController.new,
    );

class SelectedWorldStore {
  SelectedWorldStore({SharedPreferences? sharedPreferences})
    : _prefsFuture = sharedPreferences != null
          ? Future.value(sharedPreferences)
          : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  Future<String?> loadSelectedWorldId() async {
    final prefs = await _prefsFuture;
    return prefs.getString(_selectedWorldPreferenceKey);
  }

  Future<void> saveSelectedWorldId(String worldId) async {
    final prefs = await _prefsFuture;
    await prefs.setString(_selectedWorldPreferenceKey, worldId);
  }

  Future<void> clear() async {
    final prefs = await _prefsFuture;
    await prefs.remove(_selectedWorldPreferenceKey);
  }
}

class SelectedWorldController extends AsyncNotifier<String?> {
  SelectedWorldStore get _store => ref.read(selectedWorldStoreProvider);

  @override
  Future<String?> build() => _store.loadSelectedWorldId();

  Future<void> selectWorld(String worldId) async {
    state = AsyncData(worldId);
    await _store.saveSelectedWorldId(worldId);
  }

  Future<void> clearSelection() async {
    state = const AsyncData(null);
    await _store.clear();
  }
}

final currentWorldSummaryProvider = FutureProvider<WorldSummary?>((ref) async {
  final index = await ref.watch(worldIndexProvider.future);
  if (index.worlds.isEmpty) {
    return null;
  }

  final unlocks = await ref.watch(worldUnlockProvider.future);
  final selectedWorldId = ref.watch(selectedWorldIdProvider).asData?.value;

  if (selectedWorldId != null && unlocks[selectedWorldId] == true) {
    return index.worlds.firstWhere(
      (world) => world.worldId == selectedWorldId,
      orElse: () => index.worlds.first,
    );
  }

  return index.worlds.firstWhere(
    (world) => unlocks[world.worldId] == true,
    orElse: () => index.worlds.first,
  );
});

final worldProvider = FutureProvider<World>((ref) async {
  final repository = ref.watch(contentRepositoryProvider);
  final summary = await ref.watch(currentWorldSummaryProvider.future);
  if (summary == null) {
    throw ContentValidationException('No worlds are available to load.');
  }
  return repository.loadWorld(summary.assetPath);
});

class WorldProgressSummary {
  const WorldProgressSummary({
    required this.stationsCleared,
    required this.stationCount,
    required this.starsEarned,
    required this.maxStars,
  });

  final int stationsCleared;
  final int stationCount;
  final int starsEarned;
  final int maxStars;
}

final worldProgressSummaryProvider =
    FutureProvider<Map<String, WorldProgressSummary>>((ref) async {
      final repository = ref.watch(contentRepositoryProvider);
      final index = await ref.watch(worldIndexProvider.future);
      final progress = await ref.watch(progressControllerProvider.future);

      final summaries = <String, WorldProgressSummary>{};

      for (final summary in index.worlds) {
        final world = await repository.loadWorld(summary.assetPath);
        final stationCount = world.stations.length;
        var cleared = 0;
        var stars = 0;
        for (final station in world.stations) {
          final stationProgress = progress.progressFor(
            world.worldId,
            station.id,
          );
          if (stationProgress != null) {
            stars += stationProgress.bestStars;
            if (stationProgress.bestPercent >= station.passPercent) {
              cleared += 1;
            }
          }
        }
        summaries[summary.worldId] = WorldProgressSummary(
          stationsCleared: cleared,
          stationCount: stationCount,
          starsEarned: stars,
          maxStars: stationCount * 3,
        );
      }

      return summaries;
    });

bool _isWorldCompleted(ProgressState progress, World world) {
  if (world.stations.isEmpty) {
    return true;
  }

  for (final station in world.stations) {
    final stationProgress = progress.progressFor(world.worldId, station.id);
    final bestPercent = stationProgress?.bestPercent ?? 0.0;
    if (bestPercent < station.passPercent) {
      return false;
    }
  }

  return true;
}
