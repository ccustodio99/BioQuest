import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
