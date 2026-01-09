class ContentValidationException extends FormatException {
  ContentValidationException(String message) : super(message);
}

class ContentValidator {
  ContentValidator._();

  static void validateWorld(Map<String, dynamic> worldJson) {
    _requireString(worldJson, 'worldId');
    _requireString(worldJson, 'title');
    _requireString(worldJson, 'subtitle');

    final stations = worldJson['stations'];
    if (stations is! List) {
      throw ContentValidationException('World must include a stations array.');
    }

    if (stations.isEmpty) {
      throw ContentValidationException(
        'World must contain at least one station.',
      );
    }

    final stationIds = <String>{};
    final questionIds = <String>{};

    for (final entry in stations) {
      if (entry is! Map<String, dynamic>) {
        throw ContentValidationException('Each station entry must be a map.');
      }

      final stationId = _requireString(entry, 'id', parent: 'station');
      if (!stationIds.add(stationId)) {
        throw ContentValidationException('Duplicate station id "$stationId".');
      }

      _requireString(entry, 'title', parent: stationId);
      _requireString(entry, 'microLesson', parent: stationId);
      _requireBool(entry, 'isCheckpoint', parent: stationId);
      _requireBool(entry, 'isBoss', parent: stationId);

      final passPercent = entry['passPercent'];
      if (passPercent is! num) {
        throw ContentValidationException(
          'Station "$stationId" must declare a numeric passPercent.',
        );
      }
      _assertRange(passPercent.toDouble(), 0, 100, stationId);

      final questions = entry['questions'];
      if (questions is! List || questions.isEmpty) {
        throw ContentValidationException(
          'Station "$stationId" must include at least one question.',
        );
      }

      final stationQuestionIds = <String>{};
      for (final question in questions) {
        if (question is! Map<String, dynamic>) {
          throw ContentValidationException(
            'Questions for station "$stationId" must be map entries.',
          );
        }

        final questionId = _requireString(question, 'id', parent: stationId);
        if (!stationQuestionIds.add(questionId)) {
          throw ContentValidationException(
            'Duplicate question id "$questionId" in station "$stationId".',
          );
        }

        if (!questionIds.add(questionId)) {
          throw ContentValidationException(
            'Duplicate question id "$questionId" in world.',
          );
        }

        _requireString(question, 'prompt', parent: questionId);
        _requireString(question, 'explanation', parent: questionId);
        final questionType = _requireString(
          question,
          'type',
          parent: questionId,
        ).toLowerCase();

        switch (questionType) {
          case 'mcq':
            final options = _requireStringList(
              question,
              'options',
              parent: questionId,
            );
            _requireIndex(questionId, question['answerIndex'], options.length);
            break;
          case 'tf':
            _requireBool(question, 'answerBool', parent: questionId);
            break;
          case 'msq':
            final options = _requireStringList(
              question,
              'options',
              parent: questionId,
            );
            final answerIndices = _requireIntList(
              question,
              'answerIndices',
              parent: questionId,
            );
            for (final index in answerIndices) {
              _requireIndex(questionId, index, options.length);
            }
            if (answerIndices.isEmpty) {
              throw ContentValidationException(
                'Question "$questionId" must include at least one answer index.',
              );
            }
            break;
          default:
            throw ContentValidationException(
              'Question "$questionId" uses unsupported type "$questionType".',
            );
        }
      }
    }
  }

  static void _assertRange(
    double value,
    double min,
    double max,
    String stationId,
  ) {
    if (value < min || value > max) {
      throw ContentValidationException(
        'passPercent for station "$stationId" must be between $min and $max.',
      );
    }
  }

  static String _requireString(
    Map<String, dynamic> map,
    String key, {
    String? parent,
  }) {
    final value = map[key];
    if (value is! String || value.isEmpty) {
      throw ContentValidationException(
        'Missing or invalid "$key"${_context(parent)}.',
      );
    }

    return value;
  }

  static bool _requireBool(
    Map<String, dynamic> map,
    String key, {
    String? parent,
  }) {
    final value = map[key];
    if (value is! bool) {
      throw ContentValidationException(
        'Missing or invalid "$key"${_context(parent)}.',
      );
    }

    return value;
  }

  static List<String> _requireStringList(
    Map<String, dynamic> map,
    String key, {
    String? parent,
  }) {
    final list = map[key];
    if (list is! List || list.isEmpty) {
      throw ContentValidationException(
        'Missing or empty "$key"${_context(parent)}.',
      );
    }

    final castItems = <String>[];
    for (final entry in list) {
      if (entry is! String || entry.isEmpty) {
        throw ContentValidationException(
          'All "$key"${_context(parent)} values must be strings.',
        );
      }
      castItems.add(entry);
    }

    return castItems;
  }

  static List<int> _requireIntList(
    Map<String, dynamic> map,
    String key, {
    String? parent,
  }) {
    final list = map[key];
    if (list is! List || list.isEmpty) {
      throw ContentValidationException(
        'Missing or empty "$key"${_context(parent)}.',
      );
    }

    final castItems = <int>[];
    for (final entry in list) {
      if (entry is! int) {
        throw ContentValidationException(
          'All "$key"${_context(parent)} values must be integers.',
        );
      }
      castItems.add(entry);
    }

    return castItems;
  }

  static void _requireIndex(
    String questionId,
    Object? value,
    int maxExclusive,
  ) {
    if (value is! int || value < 0 || value >= maxExclusive) {
      throw ContentValidationException(
        'Question "$questionId" has an invalid answer index.',
      );
    }
  }

  static String _context(String? parent) =>
      parent == null ? '' : ' for "$parent"';
}
