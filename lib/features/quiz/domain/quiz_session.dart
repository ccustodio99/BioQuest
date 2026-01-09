import 'package:bioquest/features/content/domain/micro_lesson.dart';
import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/content/domain/world.dart';

enum QuizSessionType { station, dailyChallenge }

class QuizSession {
  QuizSession({
    required this.sessionId,
    required this.title,
    required this.passPercent,
    required this.worldId,
    required List<Question> questions,
    required this.type,
    this.stationId,
    this.microLesson,
  }) : questions = List<Question>.unmodifiable(questions);

  final String sessionId;
  final String title;
  final double passPercent;
  final String worldId;
  final String? stationId;
  final QuizSessionType type;
  final MicroLesson? microLesson;
  final List<Question> questions;

  factory QuizSession.fromStation(World world, Station station, {int? seed}) {
    final questions = station.buildQuestionSet(seed: seed);
    return QuizSession(
      sessionId: station.id,
      title: station.title,
      passPercent: station.passPercent,
      worldId: world.worldId,
      stationId: station.id,
      type: QuizSessionType.station,
      microLesson: station.microLesson,
      questions: questions,
    );
  }

  factory QuizSession.dailyChallenge({
    required World world,
    required List<Question> questions,
    required DateTime date,
  }) {
    final sessionId =
        'daily_${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return QuizSession(
      sessionId: sessionId,
      title: 'Daily Challenge',
      passPercent: 75,
      worldId: world.worldId,
      type: QuizSessionType.dailyChallenge,
      questions: questions,
    );
  }
}
