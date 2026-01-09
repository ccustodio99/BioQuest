import 'dart:collection';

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
  }) : questions = UnmodifiableListView(questions);

  final String id;
  final String title;
  final double passPercent;
  final bool isCheckpoint;
  final bool isBoss;
  final String microLesson;
  final UnmodifiableListView<Question> questions;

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
      microLesson: json['microLesson'] as String,
      questions: questionList,
    );
  }
}

class World {
  World({
    required this.worldId,
    required this.title,
    required this.subtitle,
    required List<Station> stations,
  }) : stations = UnmodifiableListView(stations);

  final String worldId;
  final String title;
  final String subtitle;
  final UnmodifiableListView<Station> stations;

  factory World.fromJson(Map<String, dynamic> json) {
    final stationList = (json['stations'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Station.fromJson)
        .toList(growable: false);

    return World(
      worldId: json['worldId'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      stations: stationList,
    );
  }
}
