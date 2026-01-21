import 'dart:collection';

import 'package:bioquest/features/content/domain/micro_lesson.dart';
import 'package:bioquest/features/content/domain/question_selection.dart';
import 'package:bioquest/features/content/domain/questions.dart';

class Station {
  Station({
    required this.id,
    required this.title,
    required this.passPercent,
    required this.isCheckpoint,
    required this.isBoss,
    required this.microLesson,
    required List<Question> questions,
    this.questionSelection,
    this.stationSpriteAsset,
    this.stationHeroAsset,
  }) : questions = UnmodifiableListView(questions);

  final String id;
  final String title;
  final double passPercent;
  final bool isCheckpoint;
  final bool isBoss;
  final MicroLesson microLesson;
  final UnmodifiableListView<Question> questions;
  final QuestionSelectionRule? questionSelection;
  final String? stationSpriteAsset;
  final String? stationHeroAsset;

  int get questionCount =>
      questionSelection?.totalQuestions ?? questions.length;

  factory Station.fromJson(Map<String, dynamic> json) {
    final questionList = (json['questions'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Question.fromJson)
        .toList(growable: false);

    return Station(
      id: json['id'] as String,
      title: json['title'] as String,
      passPercent: (json['passPercent'] as num).toDouble(),
      isCheckpoint: json['isCheckpoint'] as bool,
      isBoss: json['isBoss'] as bool,
      microLesson: MicroLesson.fromJson(json['microLesson']),
      questionSelection: json['questionSelection'] == null
          ? null
          : QuestionSelectionRule.fromJson(json['questionSelection']),
      questions: questionList,
      stationSpriteAsset: json['stationSpriteAsset'] as String?,
      stationHeroAsset: json['stationHeroAsset'] as String?,
    );
  }

  List<Question> buildQuestionSet({int? seed}) {
    if (questionSelection == null) {
      return List<Question>.unmodifiable(questions);
    }

    return questionSelection!.selectQuestions(questions, seed: seed);
  }
}

class WorldZone {
  WorldZone({required this.label, required List<String> stationIds})
    : stationIds = List<String>.unmodifiable(stationIds);

  final String label;
  final List<String> stationIds;

  factory WorldZone.fromJson(Map<String, dynamic> json) {
    final label = json['label'];
    if (label is! String || label.isEmpty) {
      throw const FormatException('Zone label is missing or invalid.');
    }

    final stationIds = json['stationIds'];
    if (stationIds is! List || stationIds.isEmpty) {
      throw const FormatException('Zone stationIds must be a non-empty list.');
    }

    final resolvedStationIds = <String>[];
    for (final entry in stationIds) {
      if (entry is! String || entry.isEmpty) {
        throw const FormatException('Zone stationIds must be strings.');
      }
      resolvedStationIds.add(entry);
    }

    return WorldZone(label: label, stationIds: resolvedStationIds);
  }
}

class World {
  World({
    required this.worldId,
    required this.title,
    required this.subtitle,
    required List<Station> stations,
    List<WorldZone> zones = const [],
  }) : stations = UnmodifiableListView(stations),
       zones = UnmodifiableListView(zones);

  final String worldId;
  final String title;
  final String subtitle;
  final UnmodifiableListView<Station> stations;
  final UnmodifiableListView<WorldZone> zones;

  factory World.fromJson(Map<String, dynamic> json) {
    final zonesRaw = json['zones'];
    var zoneList = <WorldZone>[];
    if (zonesRaw != null) {
      if (zonesRaw is! List) {
        throw const FormatException('World zones must be a list.');
      }
      zoneList = zonesRaw
          .cast<Map<String, dynamic>>()
          .map(WorldZone.fromJson)
          .toList(growable: false);
    }

    final stationList = (json['stations'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Station.fromJson)
        .toList(growable: false);

    return World(
      worldId: json['worldId'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      stations: stationList,
      zones: zoneList,
    );
  }
}
