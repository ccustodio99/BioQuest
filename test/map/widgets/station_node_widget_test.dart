import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/map/widgets/station_node.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_card.dart';

void main() {
  testWidgets('StationNode renders with BioBadge and CandyCard', (
    tester,
  ) async {
    final station = _sampleStation();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: StationNode(
              station: station,
              unlocked: true,
              bestPercent: 85,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(CandyCard), findsOneWidget);
    expect(find.byType(BioBadge), findsNWidgets(3));
    expect(find.text('Mastered'), findsOneWidget);
    expect(find.text('Checkpoint'), findsOneWidget);
    expect(find.text('Best 85%'), findsOneWidget);
  });
}

Station _sampleStation() {
  return Station.fromJson({
    'id': 'station-01',
    'title': 'Synthesis Station',
    'passPercent': 75,
    'isCheckpoint': true,
    'isBoss': false,
    'microLesson': {
      'title': 'Quick Revisions',
      'bullets': ['Recall key vocab'],
    },
    'questions': [
      {
        'id': 'q-1',
        'type': 'tf',
        'prompt': 'Do plants photosynthesize?',
        'explanation': 'Yes, they do.',
        'difficulty': 'easy',
        'answerBool': true,
      },
    ],
  });
}
