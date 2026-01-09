import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loading missing progress returns empty state', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = SharedPreferencesProgressStore(sharedPreferences: prefs);

    final progress = await store.loadProgress();

    expect(progress.worldRecords, isEmpty);
  });

  test('corrupted storage falls back to empty state', () async {
    SharedPreferences.setMockInitialValues({
      progressStorageKey: 'invalid json',
    });

    final prefs = await SharedPreferences.getInstance();
    final store = SharedPreferencesProgressStore(sharedPreferences: prefs);

    final progress = await store.loadProgress();

    expect(progress.worldRecords, isEmpty);
  });

  test('saveProgress and loadProgress round-trip station data', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = SharedPreferencesProgressStore(sharedPreferences: prefs);
    final state = ProgressState(
      worldRecords: {
        'world_1': {
          'station_one': const StationProgress(
            stationId: 'station_one',
            bestPercent: 88,
            bestStars: 2,
          ),
        },
      },
    );

    await store.saveProgress(state);
    final restored = await store.loadProgress();
    final recorded = restored.progressFor('world_1', 'station_one');

    expect(recorded, isNotNull);
    expect(recorded!.bestPercent, 88);
    expect(recorded.bestStars, 2);
  });
}
