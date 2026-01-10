import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/map/widgets/map_path_painter.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

final World _sampleWorld = World.fromJson({
  'worldId': 'test_world',
  'title': 'Test World',
  'subtitle': 'Station preview',
  'stations': [
    {
      'id': 'station_a',
      'title': 'Station Alpha',
      'passPercent': 70,
      'isCheckpoint': true,
      'isBoss': false,
      'microLesson': 'Intro lesson',
      'questions': [
        {
          'type': 'tf',
          'id': 'alpha_q1',
          'prompt': 'Offline first?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes, content is local.',
        },
      ],
    },
  ],
});

final World _lockTestWorld = World.fromJson({
  'worldId': 'lock_world',
  'title': 'Lock World',
  'subtitle': 'Locked node',
  'stations': [
    {
      'id': 'station_alpha',
      'title': 'Station Alpha',
      'passPercent': 60,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Intro',
      'questions': [
        {
          'type': 'tf',
          'id': 'alpha_q1',
          'prompt': 'First?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes',
        },
      ],
    },
    {
      'id': 'station_beta',
      'title': 'Station Beta',
      'passPercent': 70,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Second',
      'questions': [
        {
          'type': 'tf',
          'id': 'beta_q1',
          'prompt': 'Second?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes',
        },
      ],
    },
  ],
});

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
}

class _FakeProgressStore implements ProgressStore {
  @override
  Future<ProgressState> loadProgress() async => ProgressState.empty;

  @override
  Future<void> saveProgress(ProgressState state) async {}
}

void main() {
  testWidgets('MapScreen displays the loaded world', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_sampleWorld),
          ),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Test World'), findsOneWidget);
    expect(find.text('Station Alpha'), findsOneWidget);
    expect(find.text('Unlocked'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/backgrounds/bio_pattern_tile.png',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.bug_report), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is MapPathPainter,
      ),
      findsOneWidget,
    );
  });

  testWidgets('MapScreen shows error UI when loading fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_sampleWorld),
          ),
          worldProvider.overrideWith((ref) async {
            throw ContentValidationException('bad json');
          }),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Unable to load stations.'), findsOneWidget);
    expect(find.text('bad json'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });

  testWidgets('tapping locked station shows snackbar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_lockTestWorld),
          ),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Station Beta'));
    await tester.tap(find.text('Station Beta'));
    await tester.pump(); // allow snackbar animation

    expect(
      find.text('Pass Station Alpha (>= 60%) to unlock Station Beta.'),
      findsOneWidget,
    );
  });
}
