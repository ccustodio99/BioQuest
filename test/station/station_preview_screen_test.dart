import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/shared/ui/candy_button.dart';

class _FakeContentRepository implements ContentRepository {
  _FakeContentRepository(this.world);

  final World world;

  @override
  Future<World> loadWorld(String assetPath) async => world;

  @override
  Future<WorldIndex> loadWorldIndex(String assetPath) async {
    return WorldIndex(
      worlds: [
        WorldSummary(
          worldId: world.worldId,
          title: world.title,
          subtitle: world.subtitle,
          assetPath: 'test_asset',
        ),
      ],
    );
  }

  @override
  Future<List<LearningMaterial>> loadLearningMaterials(
    String assetPath,
  ) async => const <LearningMaterial>[];
}

class _FakeProgressStore implements ProgressStore {
  _FakeProgressStore(this.state);

  final ProgressState state;

  @override
  Future<ProgressState> loadProgress() async => state;

  @override
  Future<void> saveProgress(ProgressState state) async {}
}

final World _previewWorld = World.fromJson({
  'worldId': 'preview_world',
  'title': 'Preview World',
  'subtitle': 'Preview subtitle',
  'stations': [
    {
      'id': 'station_one',
      'title': 'Station One',
      'passPercent': 60,
      'isCheckpoint': true,
      'isBoss': false,
      'microLesson': 'First lesson',
      'questions': [
        {
          'type': 'tf',
          'id': 's1q1',
          'prompt': 'Question 1',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Answer explains.',
        },
      ],
    },
    {
      'id': 'station_two',
      'title': 'Station Two',
      'passPercent': 70,
      'isCheckpoint': false,
      'isBoss': true,
      'microLesson': 'Second lesson',
      'questions': [
        {
          'type': 'tf',
          'id': 's2q1',
          'prompt': 'Question 2',
          'difficulty': 'easy',
          'answerBool': false,
          'explanation': 'Explanation.',
        },
        {
          'type': 'tf',
          'id': 's2q2',
          'prompt': 'Question 3',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Explanation 2.',
        },
      ],
    },
  ],
});

void main() {
  testWidgets('Start button disabled when station locked', (tester) async {
    final lockedProgress = ProgressState(
      worldRecords: {
        _previewWorld.worldId: {
          'station_one': const StationProgress(
            stationId: 'station_one',
            bestPercent: 40,
            bestStars: 0,
          ),
        },
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_previewWorld),
          ),
          progressStoreProvider.overrideWithValue(
            _FakeProgressStore(lockedProgress),
          ),
        ],
        child: const MaterialApp(
          home: StationPreviewScreen(stationId: 'station_two'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('Pass Station One'), findsOneWidget);
    final buttonInkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(CandyButton).first,
        matching: find.byType(InkWell),
      ),
    );
    expect(buttonInkWell.onTap, isNull);
  });

  testWidgets('Start button enabled when station unlocked', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_previewWorld),
          ),
          progressStoreProvider.overrideWithValue(
            _FakeProgressStore(ProgressState()),
          ),
        ],
        child: const MaterialApp(
          home: StationPreviewScreen(stationId: 'station_one'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final buttonInkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(CandyButton).first,
        matching: find.byType(InkWell),
      ),
    );
    expect(buttonInkWell.onTap, isNotNull);
    expect(find.text('Station One'), findsOneWidget);
    expect(find.text('Questions'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });
}
