import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';

class _DummyProgressStore implements ProgressStore {
  ProgressState _state = ProgressState.empty;
  bool saveCalled = false;

  @override
  Future<ProgressState> loadProgress() async => _state;

  @override
  Future<void> saveProgress(ProgressState state) async {
    saveCalled = true;
    _state = state;
  }

  ProgressState get lastSaved => _state;
}

final World _progressTestWorld = World.fromJson({
  'worldId': 'progress_world',
  'title': 'Progress World',
  'subtitle': 'Subtitle',
  'stations': [
    {
      'id': 'station_one',
      'title': 'Station One',
      'passPercent': 60,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'First',
      'questions': [
        {
          'type': 'tf',
          'id': 's1q1',
          'prompt': 'First?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
    {
      'id': 'station_two',
      'title': 'Station Two',
      'passPercent': 70,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Second',
      'questions': [
        {
          'type': 'tf',
          'id': 's2q1',
          'prompt': 'Second?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
  ],
});

void main() {
  test('applyAttempt unlocks next station after passing', () async {
    final store = _DummyProgressStore();
    final container = ProviderContainer(
      overrides: [progressStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(progressControllerProvider.future);
    final controller = container.read(progressControllerProvider.notifier);

    await controller.applyAttempt(
      attempt: QuizAttempt(
        sessionType: QuizSessionType.station,
        sessionId: 'station_one',
        sessionTitle: 'Station One',
        worldId: _progressTestWorld.worldId,
        stationId: 'station_one',
        passPercent: 60,
        totalQuestions: 1,
        correctAnswers: 1,
        percent: 85,
        stars: 3,
        results: const [],
        startedAt: DateTime(2024, 1, 1),
        duration: Duration(seconds: 30),
        wrongByTopic: const {},
        wrongBySubtopic: const {},
        wrongByDifficulty: const {},
      ),
    );

    final resultState = container.read(progressControllerProvider);
    final storedState = resultState.value!;
    expect(
      storedState
          .progressFor(_progressTestWorld.worldId, 'station_one')
          ?.bestPercent,
      85,
    );
    expect(
      storedState.isStationUnlocked(
        _progressTestWorld,
        _progressTestWorld.stations[1],
      ),
      isTrue,
    );
    expect(await store.loadProgress(), storedState);
  });

  test('applyAttempt persists improving score even when failing', () async {
    final store = _DummyProgressStore();
    final container = ProviderContainer(
      overrides: [progressStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(progressControllerProvider.future);
    final controller = container.read(progressControllerProvider.notifier);

    await controller.applyAttempt(
      attempt: QuizAttempt(
        sessionType: QuizSessionType.station,
        sessionId: 'station_one',
        sessionTitle: 'Station One',
        worldId: _progressTestWorld.worldId,
        stationId: 'station_one',
        passPercent: 60,
        totalQuestions: 1,
        correctAnswers: 0,
        percent: 50,
        stars: 0,
        results: const [],
        startedAt: DateTime(2024, 1, 1),
        duration: Duration(seconds: 30),
        wrongByTopic: const {},
        wrongBySubtopic: const {},
        wrongByDifficulty: const {},
      ),
    );

    await controller.applyAttempt(
      attempt: QuizAttempt(
        sessionType: QuizSessionType.station,
        sessionId: 'station_one',
        sessionTitle: 'Station One',
        worldId: _progressTestWorld.worldId,
        stationId: 'station_one',
        passPercent: 60,
        totalQuestions: 1,
        correctAnswers: 1,
        percent: 55,
        stars: 1,
        results: const [],
        startedAt: DateTime(2024, 1, 1),
        duration: Duration(seconds: 30),
        wrongByTopic: const {},
        wrongBySubtopic: const {},
        wrongByDifficulty: const {},
      ),
    );

    final resultState = container.read(progressControllerProvider);
    final storedState = resultState.value!;
    expect(
      storedState
          .progressFor(_progressTestWorld.worldId, 'station_one')
          ?.bestPercent,
      55,
    );
    expect(
      storedState
          .progressFor(_progressTestWorld.worldId, 'station_one')
          ?.bestStars,
      1,
    );
  });

  test('resetProgress clears stored data', () async {
    final store = _DummyProgressStore();
    final container = ProviderContainer(
      overrides: [progressStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(progressControllerProvider.future);
    final controller = container.read(progressControllerProvider.notifier);

    await controller.applyAttempt(
      attempt: QuizAttempt(
        sessionType: QuizSessionType.station,
        sessionId: 'station_one',
        sessionTitle: 'Station One',
        worldId: _progressTestWorld.worldId,
        stationId: 'station_one',
        passPercent: 60,
        totalQuestions: 1,
        correctAnswers: 1,
        percent: 85,
        stars: 3,
        results: const [],
        startedAt: DateTime(2024, 1, 1),
        duration: Duration(seconds: 30),
        wrongByTopic: const {},
        wrongBySubtopic: const {},
        wrongByDifficulty: const {},
      ),
    );

    await controller.resetProgress();

    final resultState = container.read(progressControllerProvider);
    expect(resultState.value, ProgressState.empty);
    expect(store.saveCalled, isTrue);
    expect(store.lastSaved, ProgressState.empty);
  });

  test('setStationProgress persists station updates', () async {
    final store = _DummyProgressStore();
    final container = ProviderContainer(
      overrides: [progressStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(progressControllerProvider.future);
    final controller = container.read(progressControllerProvider.notifier);

    await controller.setStationProgress(
      worldId: _progressTestWorld.worldId,
      stationId: 'station_one',
      percent: 80,
      stars: 2,
    );

    final state = container.read(progressControllerProvider).value!;
    expect(
      state.progressFor(_progressTestWorld.worldId, 'station_one')?.bestPercent,
      80,
    );
    expect(
      state.progressFor(_progressTestWorld.worldId, 'station_one')?.bestStars,
      2,
    );
    expect(store.saveCalled, isTrue);
  });

  test('resetStations clears station progress entries', () async {
    final store = _DummyProgressStore();
    final container = ProviderContainer(
      overrides: [progressStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(progressControllerProvider.future);
    final controller = container.read(progressControllerProvider.notifier);

    await controller.setStationProgress(
      worldId: _progressTestWorld.worldId,
      stationId: 'station_one',
      percent: 80,
      stars: 2,
    );

    await controller.resetStations(
      worldId: _progressTestWorld.worldId,
      stationIds: ['station_one'],
    );

    final state = container.read(progressControllerProvider).value!;
    expect(
      state.progressFor(_progressTestWorld.worldId, 'station_one'),
      isNull,
    );
  });
}
