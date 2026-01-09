import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/models.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';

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
          'answerBool': true,
          'explanation': 'Yes, content is local.',
        },
      ],
    },
  ],
});

class _FakeContentRepository implements ContentRepository {
  _FakeContentRepository(this.loader);

  final Future<World> Function(String assetPath) loader;

  @override
  Future<World> loadWorld(String assetPath) => loader(assetPath);
}

void main() {
  testWidgets('MapScreen displays the loaded world', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository((_) async => _sampleWorld),
          ),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Test World'), findsOneWidget);
    expect(find.text('Station Alpha'), findsOneWidget);
  });

  testWidgets('MapScreen shows error UI when loading fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWithValue(
            _FakeContentRepository(
              (_) async => throw ContentValidationException('bad json'),
            ),
          ),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Unable to load stations.'), findsOneWidget);
    expect(find.text('bad json'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
