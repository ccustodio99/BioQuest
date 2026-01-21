import 'package:bioquest/features/content/domain/question_difficulty.dart';
import 'package:bioquest/features/content/domain/question_selection.dart';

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
    final stationIndex = <String, int>{};
    final questionIds = <String>{};

    for (var i = 0; i < stations.length; i += 1) {
      final entry = stations[i];
      if (entry is! Map<String, dynamic>) {
        throw ContentValidationException('Each station entry must be a map.');
      }

      final stationId = _requireString(entry, 'id', parent: 'station');
      if (!stationIds.add(stationId)) {
        throw ContentValidationException('Duplicate station id "$stationId".');
      }
      stationIndex[stationId] = i;

      _requireString(entry, 'title', parent: stationId);
      _validateMicroLesson(entry, stationId);
      _requireBool(entry, 'isCheckpoint', parent: stationId);
      _requireBool(entry, 'isBoss', parent: stationId);
      _validateOptionalString(entry, 'stationSpriteAsset', parent: stationId);
      _validateOptionalString(entry, 'stationHeroAsset', parent: stationId);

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

      final selectionRule = _parseSelectionRule(entry, stationId);
      final difficultyCounts = <QuestionDifficulty, int>{
        for (final difficulty in QuestionDifficulty.values) difficulty: 0,
      };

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
        final difficulty = _requireDifficulty(
          question,
          'difficulty',
          parent: questionId,
        );
        difficultyCounts[difficulty] = (difficultyCounts[difficulty] ?? 0) + 1;
        _validateOptionalString(question, 'topic', parent: questionId);
        _validateOptionalString(question, 'subtopic', parent: questionId);
        _validateOptionalString(question, 'cognitive', parent: questionId);
        _validateOptionalString(question, 'hint', parent: questionId);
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

      if (selectionRule != null) {
        if (selectionRule.totalQuestions > questions.length) {
          throw ContentValidationException(
            'Station "$stationId" questionSelection.total exceeds question count.',
          );
        }
        final counts = selectionRule.computeCounts();
        for (final difficulty in QuestionDifficulty.values) {
          final available = difficultyCounts[difficulty] ?? 0;
          final required = counts[difficulty] ?? 0;
          if (available < required) {
            throw ContentValidationException(
              'Station "$stationId" does not have enough ${difficulty.label} questions.',
            );
          }
        }
      }
    }

    _validateZones(worldJson, stationIds, stationIndex);
  }

  static void _validateZones(
    Map<String, dynamic> worldJson,
    Set<String> stationIds,
    Map<String, int> stationIndex,
  ) {
    if (!worldJson.containsKey('zones')) {
      return;
    }

    final zones = worldJson['zones'];
    if (zones == null) {
      return;
    }
    if (zones is! List) {
      throw ContentValidationException('World zones must be a list.');
    }

    final assignedStations = <String>{};
    var lastEndIndex = -1;
    for (final entry in zones) {
      if (entry is! Map<String, dynamic>) {
        throw ContentValidationException('Each zone entry must be a map.');
      }
      final label = _requireString(entry, 'label', parent: 'zone');
      final stationIdsRaw = entry['stationIds'];
      if (stationIdsRaw is! List || stationIdsRaw.isEmpty) {
        throw ContentValidationException(
          'Zone "$label" must include a non-empty stationIds list.',
        );
      }

      final indices = <int>[];
      for (final rawId in stationIdsRaw) {
        if (rawId is! String || rawId.isEmpty) {
          throw ContentValidationException(
            'Zone "$label" stationIds must be non-empty strings.',
          );
        }
        if (!stationIds.contains(rawId)) {
          throw ContentValidationException(
            'Zone "$label" references unknown station "$rawId".',
          );
        }
        if (!assignedStations.add(rawId)) {
          throw ContentValidationException(
            'Station "$rawId" is assigned to multiple zones.',
          );
        }
        indices.add(stationIndex[rawId] ?? -1);
      }

      if (indices.length > 1) {
        indices.sort();
        for (var i = 1; i < indices.length; i += 1) {
          if (indices[i] != indices[i - 1] + 1) {
            throw ContentValidationException(
              'Zone "$label" stationIds must be contiguous in the world order.',
            );
          }
        }
      }

      indices.sort();
      final startIndex = indices.first;
      final endIndex = indices.last;
      if (startIndex <= lastEndIndex) {
        throw ContentValidationException(
          'Zone "$label" entries must be listed in station order.',
        );
      }
      lastEndIndex = endIndex;
    }

    if (assignedStations.length != stationIds.length) {
      final missing = stationIds.difference(assignedStations).toList()..sort();
      throw ContentValidationException(
        'Zones must cover every station. Missing: ${missing.join(', ')}.',
      );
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

  static QuestionDifficulty _requireDifficulty(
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

    try {
      return QuestionDifficultyParsing.parse(value);
    } on FormatException catch (error) {
      throw ContentValidationException('${error.message}${_context(parent)}.');
    }
  }

  static void _validateOptionalString(
    Map<String, dynamic> map,
    String key, {
    String? parent,
  }) {
    if (!map.containsKey(key)) {
      return;
    }

    final value = map[key];
    if (value != null && (value is! String || value.isEmpty)) {
      throw ContentValidationException(
        '"$key"${_context(parent)} must be a non-empty string when provided.',
      );
    }
  }

  static void _validateMicroLesson(Map<String, dynamic> map, String stationId) {
    final value = map['microLesson'];
    if (value is String) {
      if (value.isEmpty) {
        throw ContentValidationException(
          'Micro-lesson for "$stationId" must be a non-empty string.',
        );
      }
      return;
    }

    if (value is! Map<String, dynamic>) {
      throw ContentValidationException(
        'Micro-lesson for "$stationId" must be a string or card object.',
      );
    }

    final title = value['title'];
    if (title is! String || title.isEmpty) {
      throw ContentValidationException(
        'Micro-lesson for "$stationId" must include a title.',
      );
    }

    final bullets = value['bullets'];
    if (bullets is! List) {
      throw ContentValidationException(
        'Micro-lesson for "$stationId" must include bullet points.',
      );
    }
    if (bullets.length < 3 || bullets.length > 7) {
      throw ContentValidationException(
        'Micro-lesson for "$stationId" must include 3 to 7 bullet points.',
      );
    }

    for (final entry in bullets) {
      if (entry is! String || entry.isEmpty) {
        throw ContentValidationException(
          'Micro-lesson bullets for "$stationId" must be non-empty strings.',
        );
      }
    }

    final imageAsset = value['imageAsset'];
    if (imageAsset != null && (imageAsset is! String || imageAsset.isEmpty)) {
      throw ContentValidationException(
        'Micro-lesson imageAsset for "$stationId" must be a string.',
      );
    }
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

  static QuestionSelectionRule? _parseSelectionRule(
    Map<String, dynamic> map,
    String stationId,
  ) {
    if (!map.containsKey('questionSelection')) {
      return null;
    }

    try {
      return QuestionSelectionRule.fromJson(map['questionSelection']);
    } on FormatException catch (error) {
      throw ContentValidationException(
        'Station "$stationId" has invalid questionSelection: ${error.message}',
      );
    }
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
