import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_validator.dart';

Map<String, dynamic> _minimalWorld() => {
  'worldId': 'test_world',
  'title': 'World',
  'subtitle': 'Sub',
  'stations': [
    {
      'id': 'station_one',
      'title': 'Station One',
      'passPercent': 60,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Intro',
      'questions': [
        {
          'type': 'mcq',
          'id': 'q_one',
          'prompt': 'Choose one',
          'options': ['A', 'B'],
          'answerIndex': 0,
          'explanation': 'Only A is correct',
        },
      ],
    },
  ],
};

void main() {
  test('ContentValidator accepts valid content', () {
    expect(
      () => ContentValidator.validateWorld(_minimalWorld()),
      returnsNormally,
    );
  });

  test('ContentValidator rejects duplicate stations', () {
    final world = _minimalWorld();
    world['stations'] = [world['stations'][0], world['stations'][0]];

    expect(
      () => ContentValidator.validateWorld(world),
      throwsA(isA<ContentValidationException>()),
    );
  });

  test('ContentValidator rejects unsupported question types', () {
    final world = _minimalWorld();
    final station = world['stations'][0] as Map<String, dynamic>;
    final questions = station['questions'] as List<dynamic>;
    final question = Map<String, dynamic>.from(
      questions[0] as Map<String, dynamic>,
    );
    question['type'] = 'invalid';
    station['questions'] = [question];

    expect(
      () => ContentValidator.validateWorld(world),
      throwsA(isA<ContentValidationException>()),
    );
  });
}
