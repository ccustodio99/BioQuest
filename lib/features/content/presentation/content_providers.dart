import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

const _worldIndexAsset = 'assets/content/worlds.json';

final contentRepositoryProvider = Provider<ContentRepository>(
  (_) => ContentRepository(),
);

final worldIndexProvider = FutureProvider<WorldIndex>((ref) {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.loadWorldIndex(_worldIndexAsset);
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
    StateNotifierProvider<SelectedWorldController, String?>((ref) {
      final store = ref.watch(selectedWorldStoreProvider);
      return SelectedWorldController(store);
    });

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

class SelectedWorldController extends StateNotifier<String?> {
  SelectedWorldController(this._store) : super(null) {
    _load();
  }

  final SelectedWorldStore _store;

  Future<void> _load() async {
    final worldId = await _store.loadSelectedWorldId();
    if (!mounted) {
      return;
    }
    state = worldId;
  }

  Future<void> selectWorld(String worldId) async {
    state = worldId;
    await _store.saveSelectedWorldId(worldId);
  }

  Future<void> clearSelection() async {
    state = null;
    await _store.clear();
  }
}

final currentWorldSummaryProvider = FutureProvider<WorldSummary?>((ref) async {
  final index = await ref.watch(worldIndexProvider.future);
  if (index.worlds.isEmpty) {
    return null;
  }

  final unlocks = await ref.watch(worldUnlockProvider.future);
  final selectedWorldId = ref.watch(selectedWorldIdProvider);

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
