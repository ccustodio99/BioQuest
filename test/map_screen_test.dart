import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/map/widgets/neon_dashed_path_painter.dart';
import 'package:bioquest/features/map/widgets/station_preview_sheet.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/widgets/station_node_icon.dart';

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

  @override
  Future<List<LearningMaterial>> loadLearningMaterials(
    String assetPath,
  ) async => const <LearningMaterial>[];
}

class _FakeProgressStore implements ProgressStore {
  _FakeProgressStore([ProgressState? initialProgress])
    : initialProgress = initialProgress ?? ProgressState.empty;

  final ProgressState initialProgress;

  @override
  Future<ProgressState> loadProgress() async => initialProgress;

  @override
  Future<void> saveProgress(ProgressState state) async {}
}

void main() {
  testWidgets('MapScreen renders quest nodes and neon path', (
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
        child: const MaterialApp(home: MapScreen(enableIdleAnimations: false)),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Test World'), findsOneWidget);
    expect(find.byType(StationNodeIcon), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is NeonDashedPathPainter,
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
        child: const MaterialApp(home: MapScreen(enableIdleAnimations: false)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Unable to load stations.'), findsOneWidget);
    expect(find.text('bad json'), findsOneWidget);
    expect(find.byType(CandyPillButton), findsOneWidget);
  });

  testWidgets('Locked nodes stay locked until progress updates', (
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
        child: const MaterialApp(home: MapScreen(enableIdleAnimations: false)),
      ),
    );

    await tester.pumpAndSettle();

    final lockedNode = find.byKey(const ValueKey('quest_node_station_beta'));
    await tester.ensureVisible(lockedNode);
    await tester.tap(lockedNode, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(StationPreviewSheet), findsOneWidget);
    expect(
      find.textContaining('Conquer the Station Alpha challenge'),
      findsOneWidget,
    );

    Navigator.of(tester.element(find.byType(StationPreviewSheet))).pop();
    await tester.pumpAndSettle();

    final unlockedNode = find.byKey(const ValueKey('quest_node_station_alpha'));
    await tester.ensureVisible(unlockedNode);
    await tester.tap(unlockedNode, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(StationPreviewSheet), findsOneWidget);

    final completedProgress = ProgressState(
      worldRecords: {
        _lockTestWorld.worldId: {
          'station_alpha': const StationProgress(
            stationId: 'station_alpha',
            bestPercent: 80,
            bestStars: 2,
          ),
        },
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_lockTestWorld),
          ),
          progressStoreProvider.overrideWithValue(
            _FakeProgressStore(completedProgress),
          ),
        ],
        child: const MaterialApp(home: MapScreen(enableIdleAnimations: false)),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(lockedNode);
    await tester.tap(lockedNode, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(StationPreviewSheet), findsOneWidget);
  });
}
