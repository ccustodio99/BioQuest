import 'dart:collection';

sealed class Question {
  const Question._({
    required this.id,
    required this.prompt,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final String explanation;

  factory Question.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] as String).toLowerCase();
    switch (type) {
      case 'mcq':
        return McqQuestion._fromJson(json);
      case 'tf':
        return TfQuestion._fromJson(json);
      case 'msq':
        return MsqQuestion._fromJson(json);
      default:
        throw FormatException('Unknown question type "$type".');
    }
  }
}

final class McqQuestion extends Question {
  McqQuestion._({
    required String id,
    required String prompt,
    required String explanation,
    required List<String> options,
    required this.answerIndex,
  }) : assert(options.isNotEmpty),
       options = List<String>.unmodifiable(options),
       super._(id: id, prompt: prompt, explanation: explanation);

  factory McqQuestion._fromJson(Map<String, dynamic> json) {
    return McqQuestion._(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      options: List<String>.from(json['options'] as List<dynamic>),
      answerIndex: json['answerIndex'] as int,
    );
  }

  final List<String> options;
  final int answerIndex;
}

final class TfQuestion extends Question {
  const TfQuestion._({
    required String id,
    required String prompt,
    required String explanation,
    required this.answerBool,
  }) : super._(id: id, prompt: prompt, explanation: explanation);

  factory TfQuestion._fromJson(Map<String, dynamic> json) {
    return TfQuestion._(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      answerBool: json['answerBool'] as bool,
    );
  }

  final bool answerBool;
}

final class MsqQuestion extends Question {
  MsqQuestion._({
    required String id,
    required String prompt,
    required String explanation,
    required List<String> options,
    required List<int> answerIndices,
  }) : assert(options.isNotEmpty),
       assert(answerIndices.isNotEmpty),
       options = List<String>.unmodifiable(options),
       answerIndices = List<int>.unmodifiable(answerIndices),
       super._(id: id, prompt: prompt, explanation: explanation);

  factory MsqQuestion._fromJson(Map<String, dynamic> json) {
    return MsqQuestion._(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      options: List<String>.from(json['options'] as List<dynamic>),
      answerIndices: List<int>.from(json['answerIndices'] as List<dynamic>),
    );
  }

  final List<String> options;
  final List<int> answerIndices;
}

class Station {
  const Station({
    required this.id,
    required this.title,
    required this.passPercent,
    required this.isCheckpoint,
    required this.isBoss,
    required this.microLesson,
    required this.questions,
  });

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
      questions: UnmodifiableListView(questionList),
    );
  }
}

class World {
  const World({
    required this.worldId,
    required this.title,
    required this.subtitle,
    required this.stations,
  });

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
      stations: UnmodifiableListView(stationList),
    );
  }
}
