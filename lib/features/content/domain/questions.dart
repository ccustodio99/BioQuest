import 'package:bioquest/features/content/domain/question_difficulty.dart';

sealed class Question {
  const Question._({
    required this.id,
    required this.prompt,
    required this.explanation,
    required this.difficulty,
    required this.topic,
    required this.subtopic,
    required this.cognitive,
    required this.hint,
  });

  final String id;
  final String prompt;
  final String explanation;
  final QuestionDifficulty difficulty;
  final String? topic;
  final String? subtopic;
  final String? cognitive;
  final String? hint;

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'];
    if (rawType is! String) {
      throw FormatException('Question type is missing or invalid.');
    }

    final difficultyRaw = json['difficulty'];
    if (difficultyRaw is! String) {
      throw FormatException('Question difficulty is missing or invalid.');
    }

    final difficulty = QuestionDifficultyParsing.parse(difficultyRaw);
    final topic = json['topic'] as String?;
    final subtopic = json['subtopic'] as String?;
    final cognitive = json['cognitive'] as String?;
    final hint = json['hint'] as String?;

    final type = rawType.toLowerCase();
    switch (type) {
      case 'mcq':
        return McqQuestion._fromJson(
          json,
          difficulty: difficulty,
          topic: topic,
          subtopic: subtopic,
          cognitive: cognitive,
          hint: hint,
        );
      case 'tf':
        return TfQuestion._fromJson(
          json,
          difficulty: difficulty,
          topic: topic,
          subtopic: subtopic,
          cognitive: cognitive,
          hint: hint,
        );
      case 'msq':
        return MsqQuestion._fromJson(
          json,
          difficulty: difficulty,
          topic: topic,
          subtopic: subtopic,
          cognitive: cognitive,
          hint: hint,
        );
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
    required QuestionDifficulty difficulty,
    required String? topic,
    required String? subtopic,
    required String? cognitive,
    required String? hint,
    required List<String> options,
    required this.answerIndex,
  }) : assert(options.isNotEmpty),
       options = List<String>.unmodifiable(options),
       super._(
         id: id,
         prompt: prompt,
         explanation: explanation,
         difficulty: difficulty,
         topic: topic,
         subtopic: subtopic,
         cognitive: cognitive,
         hint: hint,
       );

  factory McqQuestion._fromJson(
    Map<String, dynamic> json, {
    required QuestionDifficulty difficulty,
    required String? topic,
    required String? subtopic,
    required String? cognitive,
    required String? hint,
  }) {
    return McqQuestion._(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      difficulty: difficulty,
      topic: topic,
      subtopic: subtopic,
      cognitive: cognitive,
      hint: hint,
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
    required QuestionDifficulty difficulty,
    required String? topic,
    required String? subtopic,
    required String? cognitive,
    required String? hint,
    required this.answerBool,
  }) : super._(
         id: id,
         prompt: prompt,
         explanation: explanation,
         difficulty: difficulty,
         topic: topic,
         subtopic: subtopic,
         cognitive: cognitive,
         hint: hint,
       );

  factory TfQuestion._fromJson(
    Map<String, dynamic> json, {
    required QuestionDifficulty difficulty,
    required String? topic,
    required String? subtopic,
    required String? cognitive,
    required String? hint,
  }) {
    return TfQuestion._(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      difficulty: difficulty,
      topic: topic,
      subtopic: subtopic,
      cognitive: cognitive,
      hint: hint,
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
    required QuestionDifficulty difficulty,
    required String? topic,
    required String? subtopic,
    required String? cognitive,
    required String? hint,
    required List<String> options,
    required List<int> answerIndices,
  }) : assert(options.isNotEmpty),
       assert(answerIndices.isNotEmpty),
       options = List<String>.unmodifiable(options),
       answerIndices = List<int>.unmodifiable(answerIndices),
       super._(
         id: id,
         prompt: prompt,
         explanation: explanation,
         difficulty: difficulty,
         topic: topic,
         subtopic: subtopic,
         cognitive: cognitive,
         hint: hint,
       );

  factory MsqQuestion._fromJson(
    Map<String, dynamic> json, {
    required QuestionDifficulty difficulty,
    required String? topic,
    required String? subtopic,
    required String? cognitive,
    required String? hint,
  }) {
    return MsqQuestion._(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      difficulty: difficulty,
      topic: topic,
      subtopic: subtopic,
      cognitive: cognitive,
      hint: hint,
      options: List<String>.from(json['options'] as List<dynamic>),
      answerIndices: List<int>.from(json['answerIndices'] as List<dynamic>),
    );
  }

  final List<String> options;
  final List<int> answerIndices;
}
