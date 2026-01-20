import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';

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

  Future<void> applyAttempt({required QuizAttempt attempt}) async {
    final store = ref.read(progressStoreProvider);
    final currentState = state.value ?? ProgressState.empty;
    var updated = currentState.logAttempt(_logFromAttempt(attempt));

    if (attempt.sessionType == QuizSessionType.station) {
      if (attempt.stationId != null) {
        updated = updated.updateStationResult(
          worldId: attempt.worldId,
          stationId: attempt.stationId!,
          percent: attempt.percent,
          stars: attempt.stars,
        );
      }
    }

    if (attempt.sessionType == QuizSessionType.dailyChallenge) {
      final todayKey = _dateKey(attempt.startedAt);
      final rewardEligible = currentState.dailyChallenge.isRewardAvailable(
        attempt.worldId,
        todayKey,
      );
      updated = updated.applyDailyChallenge(
        completedDate: todayKey,
        worldId: attempt.worldId,
        percent: attempt.percent,
        rewardEligible: rewardEligible,
      );
    }

    state = AsyncValue.data(updated);
    await store.saveProgress(updated);
  }

  Future<void> setStationProgress({
    required String worldId,
    required String stationId,
    required double percent,
    required int stars,
  }) async {
    final store = ref.read(progressStoreProvider);
    final currentState = state.value ?? ProgressState.empty;
    final updated = currentState.updateStationResult(
      worldId: worldId,
      stationId: stationId,
      percent: percent,
      stars: stars,
    );
    if (identical(updated, currentState)) {
      return;
    }
    state = AsyncValue.data(updated);
    await store.saveProgress(updated);
  }

  Future<void> resetStations({
    required String worldId,
    required Iterable<String> stationIds,
  }) async {
    final store = ref.read(progressStoreProvider);
    final currentState = state.value ?? ProgressState.empty;
    final updated = currentState.resetStations(
      worldId: worldId,
      stationIds: stationIds,
    );
    if (identical(updated, currentState)) {
      return;
    }
    state = AsyncValue.data(updated);
    await store.saveProgress(updated);
  }

  Future<bool> spendBooster(BoosterType type) async {
    final store = ref.read(progressStoreProvider);
    final currentState = state.value ?? ProgressState.empty;
    final updated = currentState.spendBooster(type);
    if (identical(updated, currentState)) {
      return false;
    }
    state = AsyncValue.data(updated);
    await store.saveProgress(updated);
    return true;
  }

  Future<void> resetProgress() async {
    final store = ref.read(progressStoreProvider);
    state = AsyncValue.data(ProgressState.empty);
    await store.saveProgress(ProgressState.empty);
  }

  AttemptLog _logFromAttempt(QuizAttempt attempt) {
    return AttemptLog(
      sessionType: attempt.sessionType.name,
      sessionId: attempt.sessionId,
      worldId: attempt.worldId,
      stationId: attempt.stationId,
      startedAt: attempt.startedAt,
      durationSeconds: attempt.duration.inSeconds,
      totalQuestions: attempt.totalQuestions,
      correctAnswers: attempt.correctAnswers,
      percent: attempt.percent,
      stars: attempt.stars,
      wrongByTopic: attempt.wrongByTopic,
      wrongBySubtopic: attempt.wrongBySubtopic,
      wrongByDifficulty: attempt.wrongByDifficulty,
    );
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
