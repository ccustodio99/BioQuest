import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:flame/game.dart' show GameWidget;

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

class _TrackingNavigatorObserver extends NavigatorObserver {
  final pushedRoutes = <String?>[];
  final pushedArguments = <Object?>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route.settings.name);
    pushedArguments.add(route.settings.arguments);
    super.didPush(route, previousRoute);
  }
}

Route<dynamic> _testGenerateRoute(RouteSettings settings) {
  return MaterialPageRoute(
    settings: settings,
    builder: (_) => const Scaffold(body: SizedBox.shrink()),
  );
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
        child: const MaterialApp(home: MapScreen(enableIdleAnimations: false)),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byWidgetPredicate((widget) => widget is GameWidget),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.settings), findsOneWidget);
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

  testWidgets('tapping unlocked station starts quiz', (
    WidgetTester tester,
  ) async {
    final observer = _TrackingNavigatorObserver();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_sampleWorld),
          ),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: MaterialApp(
          home: const MapScreen(enableIdleAnimations: false),
          onGenerateRoute: _testGenerateRoute,
          navigatorObservers: [observer],
        ),
      ),
    );

    await tester.pumpAndSettle();

    final semantics = tester.ensureSemantics();
    final unlockedNode = find.semantics.byLabel('Station Alpha');
    tester.semantics.tap(unlockedNode);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, QuizScreen.routeName);
    expect(observer.pushedArguments.last, isA<QuizSession>());
    semantics.dispose();
  });

  testWidgets('long press opens station preview', (WidgetTester tester) async {
    final observer = _TrackingNavigatorObserver();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_sampleWorld),
          ),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: MaterialApp(
          home: const MapScreen(enableIdleAnimations: false),
          onGenerateRoute: _testGenerateRoute,
          navigatorObservers: [observer],
        ),
      ),
    );

    await tester.pumpAndSettle();

    final semantics = tester.ensureSemantics();
    final unlockedNode = find.semantics.byLabel('Station Alpha');
    tester.semantics.longPress(unlockedNode);
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, StationPreviewScreen.routeName);
    expect(observer.pushedArguments.last, 'station_a');
    semantics.dispose();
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
        child: const MaterialApp(home: MapScreen(enableIdleAnimations: false)),
      ),
    );

    await tester.pumpAndSettle();

    final semantics = tester.ensureSemantics();
    final lockedNode = find.semantics.byLabel('Station Beta');
    tester.semantics.tap(lockedNode);
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Pass Station Alpha (>= 60%) to unlock Station Beta.'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
