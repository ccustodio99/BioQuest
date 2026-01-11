import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/map/widgets/level_popup_sheet.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';

final World _uxWorld = World.fromJson({
  'worldId': 'ux_world',
  'title': 'UX Checklist',
  'subtitle': 'Station overview',
  'stations': [
    {
      'id': 'station_alpha',
      'title': 'Station Alpha',
      'passPercent': 60,
      'isCheckpoint': true,
      'isBoss': false,
      'microLesson': 'Overview',
      'questions': [
        {
          'type': 'tf',
          'id': 'alpha_q1',
          'prompt': 'Test your intuition?',
          'difficulty': 'easy',
          'answerBool': true,
          'explanation': 'Always test!',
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

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route.settings.name);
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
  testWidgets('Primary CTA buttons meet the min tap target', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: CandyPillButton(label: 'Play', onPressed: () {}),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    final size = tester.getSize(find.byType(CandyPillButton));
    expect(size.height, greaterThanOrEqualTo(AppTheme.minTapTargetSize));
  });

  testWidgets('Quiz screen exposes semantics for the submit action', (
    WidgetTester tester,
  ) async {
    final session = QuizSession.fromStation(_uxWorld, _uxWorld.stations.first);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressStoreProvider.overrideWithValue(_FakeProgressStore()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: QuizScreen(session: session),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Submit',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Map shows node semantics and taps start the quiz', (
    WidgetTester tester,
  ) async {
    final observer = _TrackingNavigatorObserver();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(_uxWorld),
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
    final semanticsHandle = tester.ensureSemantics();
    expect(find.semantics.byLabel('Station Alpha'), findsOneWidget);

    final unlockedNode = find.semantics.byLabel('Station Alpha');
    tester.semantics.tap(unlockedNode);
    await tester.pumpAndSettle();

    expect(observer.pushedRoutes.last, QuizScreen.routeName);
    expect(find.byType(LevelPopupSheet), findsNothing);
    semanticsHandle.dispose();
  });
}
