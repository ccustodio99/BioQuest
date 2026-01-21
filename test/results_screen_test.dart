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
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/content/domain/question_difficulty.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/results/results_screen.dart';
import 'package:bioquest/shared/widgets/candy_action_button.dart';

class _TestContentRepository implements ContentRepository {
  _TestContentRepository(this.world);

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

class _DummyProgressStore implements ProgressStore {
  ProgressState _state = ProgressState.empty;

  @override
  Future<ProgressState> loadProgress() async => _state;

  @override
  Future<void> saveProgress(ProgressState state) async {
    _state = state;
  }
}

final World _resultsWorld = World.fromJson({
  'worldId': 'results_world',
  'title': 'Results World',
  'subtitle': 'Parent world',
  'stations': [
    {
      'id': 'station_one',
      'title': 'Station One',
      'passPercent': 60,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Lesson One',
      'questions': [
        {
          'type': 'mcq',
          'id': 'r1q1',
          'prompt': 'First question?',
          'difficulty': 'easy',
          'options': ['Option A', 'Option B'],
          'answerIndex': 1,
          'explanation': 'Use B.',
        },
      ],
    },
    {
      'id': 'station_two',
      'title': 'Station Two',
      'passPercent': 70,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Lesson Two',
      'questions': [
        {
          'type': 'tf',
          'id': 'r2q1',
          'prompt': 'Second question?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Yes.',
        },
      ],
    },
  ],
});

final QuizAttempt _resultsAttempt = QuizAttempt(
  sessionType: QuizSessionType.station,
  sessionId: 'station_one',
  sessionTitle: 'Station One',
  worldId: 'results_world',
  stationId: 'station_one',
  passPercent: 60,
  totalQuestions: 1,
  correctAnswers: 1,
  percent: 100,
  stars: 3,
  startedAt: DateTime(2024, 1, 1),
  duration: Duration(seconds: 45),
  wrongByTopic: const {},
  wrongBySubtopic: const {},
  wrongByDifficulty: const {},
  results: const [
    QuestionResult(
      questionId: 'r1q1',
      prompt: 'First question?',
      correct: false,
      explanation: 'Use B.',
      type: 'mcq',
      correctAnswer: 'Option B',
      difficulty: QuestionDifficulty.easy,
      topic: 'Results',
      subtopic: 'Intro',
      cognitive: 'recall',
    ),
  ],
);

void main() {
  testWidgets('ResultsScreen renders summary and continue button', (
    WidgetTester tester,
  ) async {
    final store = _DummyProgressStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _TestContentRepository(_resultsWorld),
          ),
          progressStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(home: ResultsScreen(attempt: _resultsAttempt)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Station One'), findsOneWidget);
    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('Correct answer: Option B'), findsOneWidget);
    expect(find.text('Continue to Station Two'), findsOneWidget);
    expect(find.byType(CandyActionButton), findsWidgets);
  });
}
