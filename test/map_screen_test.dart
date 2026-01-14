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
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/widgets/station_node_icon.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';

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

final World _episodeWorld = World.fromJson({
  'worldId': 'episode_world',
  'title': 'Episode World',
  'subtitle': 'Episode separators',
  'stations': [
    {
      'id': 'station_one',
      'title': 'Station One',
      'passPercent': 60,
      'isCheckpoint': true,
      'isBoss': false,
      'microLesson': 'Intro',
      'questions': [
        {
          'type': 'tf',
          'id': 'episode_q1',
          'prompt': 'Start here?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
    {
      'id': 'station_two',
      'title': 'Station Two',
      'passPercent': 65,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Second stop',
      'questions': [
        {
          'type': 'tf',
          'id': 'episode_q2',
          'prompt': 'Second?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
    {
      'id': 'station_three',
      'title': 'Station Three',
      'passPercent': 70,
      'isCheckpoint': true,
      'isBoss': false,
      'microLesson': 'Checkpoint',
      'questions': [
        {
          'type': 'tf',
          'id': 'episode_q3',
          'prompt': 'Checkpoint?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
    {
      'id': 'station_four',
      'title': 'Station Four',
      'passPercent': 75,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Fourth stop',
      'questions': [
        {
          'type': 'tf',
          'id': 'episode_q4',
          'prompt': 'Fourth?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
    {
      'id': 'station_five',
      'title': 'Station Five',
      'passPercent': 80,
      'isCheckpoint': false,
      'isBoss': true,
      'microLesson': 'Boss',
      'questions': [
        {
          'type': 'tf',
          'id': 'episode_q5',
          'prompt': 'Boss?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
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
  testWidgets('MapScreen renders nodes without overflow', (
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

    expect(tester.takeException(), isNull);
    expect(find.byType(StationNodeIcon), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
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
    expect(find.byType(CandyPillButton), findsOneWidget);
  });

  testWidgets('MapScreen keeps one path painter with episode separators', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_episodeWorld),
          ),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is MapPathPainter,
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('episode_separator_0')), findsOneWidget);
  });

  testWidgets('tapping unlocked station opens preview screen', (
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

    final unlockedNode = find.byType(StationNodeIcon).first;
    await tester.ensureVisible(unlockedNode);
    await tester.tap(unlockedNode, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(StationPreviewScreen), findsOneWidget);
    expect(find.text('Station Preview'), findsOneWidget);
  });

  testWidgets('tapping locked station shows tooltip bubble', (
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

    final lockedNode = find.byType(StationNodeIcon).at(1);
    await tester.ensureVisible(lockedNode);
    await tester.tap(lockedNode, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.text('Finish the previous station to unlock this.'),
      findsOneWidget,
    );
  });
}
