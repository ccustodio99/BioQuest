import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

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
  test('stars calculation honors thresholds', () {
    expect(ProgressState.starsFor(95, 65), 3);
    expect(ProgressState.starsFor(80, 65), 2);
    expect(ProgressState.starsFor(66, 65), 1);
    expect(ProgressState.starsFor(64.9, 65), 0);
  });

  test('unlock logic requires passing previous station', () {
    final stationOne = _progressTestWorld.stations[0];
    final stationTwo = _progressTestWorld.stations[1];

    var state = ProgressState();

    // Station two remains locked initially.
    expect(state.isStationUnlocked(_progressTestWorld, stationTwo), isFalse);

    state = state.updateStationResult(
      worldId: _progressTestWorld.worldId,
      stationId: stationOne.id,
      percent: stationOne.passPercent,
      stars: 1,
    );

    expect(state.isStationUnlocked(_progressTestWorld, stationTwo), isTrue);
  });

  test('updateStationResult retains best percent and star counts', () {
    var state = ProgressState();
    state = state.updateStationResult(
      worldId: _progressTestWorld.worldId,
      stationId: 'station_one',
      percent: 55,
      stars: 0,
    );

    state = state.updateStationResult(
      worldId: _progressTestWorld.worldId,
      stationId: 'station_one',
      percent: 70,
      stars: 2,
    );

    state = state.updateStationResult(
      worldId: _progressTestWorld.worldId,
      stationId: 'station_one',
      percent: 68,
      stars: 3,
    );

    final stored = state.progressFor(
      _progressTestWorld.worldId,
      'station_one',
    )!;
    expect(stored.bestPercent, 70);
    expect(stored.bestStars, 3);
  });

  test('resetStations clears progress and relocks downstream stations', () {
    final stationOne = _progressTestWorld.stations[0];
    final stationTwo = _progressTestWorld.stations[1];

    var state = ProgressState();
    state = state.updateStationResult(
      worldId: _progressTestWorld.worldId,
      stationId: stationOne.id,
      percent: stationOne.passPercent,
      stars: 2,
    );
    state = state.updateStationResult(
      worldId: _progressTestWorld.worldId,
      stationId: stationTwo.id,
      percent: stationTwo.passPercent,
      stars: 3,
    );

    state = state.resetStations(
      worldId: _progressTestWorld.worldId,
      stationIds: [stationOne.id, stationTwo.id],
    );

    expect(
      state.progressFor(_progressTestWorld.worldId, stationOne.id),
      isNull,
    );
    expect(
      state.progressFor(_progressTestWorld.worldId, stationTwo.id),
      isNull,
    );
    expect(state.isStationUnlocked(_progressTestWorld, stationTwo), isFalse);
  });
}
