import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/app/router.dart';
import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/content/domain/question_difficulty.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/features/results/results_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/widgets/station_node_icon.dart';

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
  @override
  Future<ProgressState> loadProgress() async => ProgressState.empty;

  @override
  Future<void> saveProgress(ProgressState state) async {}
}

class _TrackingNavigatorObserver extends NavigatorObserver {
  final pushedRoutes = <String?>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route.settings.name);
    super.didPush(route, previousRoute);
  }
}

final World _navigationWorld = World.fromJson({
  'worldId': 'nav_world',
  'title': 'Navigation World',
  'subtitle': 'Testing routing',
  'stations': [
    {
      'id': 'station_alpha',
      'title': 'Station Alpha',
      'passPercent': 60,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'First',
      'questions': [
        {
          'type': 'tf',
          'id': 'alpha_q1',
          'prompt': 'Preview?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes',
        },
      ],
    },
  ],
});

final QuizAttempt _navigationAttempt = QuizAttempt(
  sessionType: QuizSessionType.station,
  sessionId: 'station_alpha',
  sessionTitle: 'Station Alpha',
  worldId: 'nav_world',
  stationId: 'station_alpha',
  passPercent: 60,
  totalQuestions: 1,
  correctAnswers: 1,
  percent: 100,
  stars: 3,
  startedAt: DateTime(2024, 1, 1),
  duration: Duration(seconds: 30),
  wrongByTopic: const {},
  wrongBySubtopic: const {},
  wrongByDifficulty: const {},
  results: const [
    QuestionResult(
      questionId: 'alpha_q1',
      prompt: 'Preview?',
      correct: true,
      explanation: 'Yes',
      type: 'tf',
      correctAnswer: 'True',
      difficulty: QuestionDifficulty.easy,
      topic: 'Test',
      subtopic: 'Preview',
      cognitive: 'recall',
    ),
  ],
);

void main() {
  testWidgets('routing flows from Map -> Station -> Quiz -> Results -> Map', (
    WidgetTester tester,
  ) async {
    final observer = _TrackingNavigatorObserver();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_navigationWorld),
          ),
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: MaterialApp(
          initialRoute: MapScreen.routeName,
          onGenerateRoute: AppRouter.generate,
          navigatorObservers: [observer],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(StationNodeIcon), findsOneWidget);

    final navigatorState = tester.state<NavigatorState>(find.byType(Navigator));
    navigatorState.pushNamed(
      StationPreviewScreen.routeName,
      arguments: _navigationWorld.stations.first.id,
    );
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, StationPreviewScreen.routeName);

    final session = QuizSession.fromStation(
      _navigationWorld,
      _navigationWorld.stations.first,
      seed: 1,
    );
    navigatorState.pushNamed(QuizScreen.routeName, arguments: session);
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, QuizScreen.routeName);

    navigatorState.pushNamed(
      ResultsScreen.routeName,
      arguments: _navigationAttempt,
    );
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, ResultsScreen.routeName);

    navigatorState.pushNamedAndRemoveUntil(
      MapScreen.routeName,
      (route) => false,
    );
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, MapScreen.routeName);
    expect(find.byType(StationNodeIcon), findsOneWidget);
  });
}
