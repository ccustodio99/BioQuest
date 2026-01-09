import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

final progressStoreProvider = Provider<ProgressStore>(
  (_) => SharedPreferencesProgressStore(),
);

final progressControllerProvider =
    AsyncNotifierProvider<ProgressController, ProgressState>(
      ProgressController.new,
    );

class ProgressController extends AsyncNotifier<ProgressState> {
  @override
  Future<ProgressState> build() async {
    try {
      final store = ref.watch(progressStoreProvider);
      return await store.loadProgress();
    } catch (_) {
      return ProgressState.empty;
    }
  }

  Future<void> applyAttempt({
    required String stationId,
    required double score,
    required int stars,
    required bool passed,
  }) async {
    final store = ref.read(progressStoreProvider);
    final currentState = state.value ?? ProgressState.empty;
    final updated = currentState.updateStationResult(
      stationId: stationId,
      percent: score,
      stars: stars,
    );
    final shouldUpdate = passed || !identical(updated, currentState);
    if (!shouldUpdate) {
      return;
    }

    state = AsyncValue.data(updated);
    await store.saveProgress(updated);
  }

  Future<void> resetProgress() async {
    final store = ref.read(progressStoreProvider);
    state = AsyncValue.data(ProgressState.empty);
    await store.saveProgress(ProgressState.empty);
  }
}
