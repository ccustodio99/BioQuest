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
          'difficulty': 'easy',
          'options': ['A', 'B'],
          'answerIndex': 0,
          'explanation': 'Only A is correct',
        },
      ],
    },
  ],
};

Map<String, dynamic> _twoStationWorld() => {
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
          'difficulty': 'easy',
          'options': ['A', 'B'],
          'answerIndex': 0,
          'explanation': 'Only A is correct',
        },
      ],
    },
    {
      'id': 'station_two',
      'title': 'Station Two',
      'passPercent': 60,
      'isCheckpoint': false,
      'isBoss': false,
      'microLesson': 'Intro',
      'questions': [
        {
          'type': 'mcq',
          'id': 'q_two',
          'prompt': 'Choose two',
          'difficulty': 'easy',
          'options': ['A', 'B'],
          'answerIndex': 1,
          'explanation': 'Only B is correct',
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

  test('ContentValidator accepts micro-lesson cards', () {
    final world = _minimalWorld();
    final station = world['stations'][0] as Map<String, dynamic>;
    station['microLesson'] = {
      'title': 'Quick Fix',
      'bullets': ['Point one', 'Point two', 'Point three'],
    };

    expect(() => ContentValidator.validateWorld(world), returnsNormally);
  });

  test('ContentValidator accepts question selection rules', () {
    final world = _minimalWorld();
    final station = world['stations'][0] as Map<String, dynamic>;
    station['questionSelection'] = {
      'total': 1,
      'difficulty': {'easy': 100},
    };

    expect(() => ContentValidator.validateWorld(world), returnsNormally);
  });

  test('ContentValidator rejects micro-lesson with too few bullets', () {
    final world = _minimalWorld();
    final station = world['stations'][0] as Map<String, dynamic>;
    station['microLesson'] = {
      'title': 'Too short',
      'bullets': ['One', 'Two'],
    };

    expect(
      () => ContentValidator.validateWorld(world),
      throwsA(isA<ContentValidationException>()),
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

  test('ContentValidator accepts zones that cover stations', () {
    final world = _twoStationWorld();
    world['zones'] = [
      {
        'label': 'Zone One',
        'stationIds': ['station_one', 'station_two'],
      },
    ];

    expect(() => ContentValidator.validateWorld(world), returnsNormally);
  });

  test('ContentValidator rejects zones that miss stations', () {
    final world = _twoStationWorld();
    world['zones'] = [
      {
        'label': 'Zone One',
        'stationIds': ['station_one'],
      },
    ];

    expect(
      () => ContentValidator.validateWorld(world),
      throwsA(isA<ContentValidationException>()),
    );
  });
}
