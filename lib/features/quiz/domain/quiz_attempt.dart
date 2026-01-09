import 'package:bioquest/features/content/domain/question_difficulty.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';

class QuestionResult {
  const QuestionResult({
    required this.questionId,
    required this.prompt,
    required this.correct,
    required this.explanation,
    required this.type,
    required this.correctAnswer,
    required this.difficulty,
    required this.topic,
    required this.subtopic,
    required this.cognitive,
  });

  final String questionId;
  final String prompt;
  final bool correct;
  final String explanation;
  final String type;
  final String correctAnswer;
  final QuestionDifficulty difficulty;
  final String? topic;
  final String? subtopic;
  final String? cognitive;
}

class QuizAttempt {
  const QuizAttempt({
    required this.sessionType,
    required this.sessionId,
    required this.sessionTitle,
    required this.worldId,
    required this.passPercent,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.percent,
    required this.stars,
    required this.results,
    required this.startedAt,
    required this.duration,
    required this.wrongByTopic,
    required this.wrongBySubtopic,
    required this.wrongByDifficulty,
    this.stationId,
  });

  final QuizSessionType sessionType;
  final String sessionId;
  final String sessionTitle;
  final String worldId;
  final String? stationId;
  final double passPercent;
  final int totalQuestions;
  final int correctAnswers;
  final double percent;
  final int stars;
  final List<QuestionResult> results;
  final DateTime startedAt;
  final Duration duration;
  final Map<String, int> wrongByTopic;
  final Map<String, int> wrongBySubtopic;
  final Map<String, int> wrongByDifficulty;

  bool get passed => percent >= passPercent;

  QuizAttempt copyWith({
    List<QuestionResult>? results,
    Map<String, int>? wrongByTopic,
    Map<String, int>? wrongBySubtopic,
    Map<String, int>? wrongByDifficulty,
  }) {
    return QuizAttempt(
      sessionType: sessionType,
      sessionId: sessionId,
      sessionTitle: sessionTitle,
      worldId: worldId,
      stationId: stationId,
      passPercent: passPercent,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      percent: percent,
      stars: stars,
      results: results ?? this.results,
      startedAt: startedAt,
      duration: duration,
      wrongByTopic: wrongByTopic ?? this.wrongByTopic,
      wrongBySubtopic: wrongBySubtopic ?? this.wrongBySubtopic,
      wrongByDifficulty: wrongByDifficulty ?? this.wrongByDifficulty,
    );
  }

  factory QuizAttempt.fromState({
    required QuizSession session,
    required List<QuestionResult> results,
    required DateTime startedAt,
    required Duration duration,
  }) {
    final total = results.length;
    final correct = results.where((entry) => entry.correct).length;
    final percent = total == 0 ? 0.0 : (correct / total) * 100;
    final stars = ProgressState.starsFor(percent, session.passPercent);
    return QuizAttempt(
      sessionType: session.type,
      sessionId: session.sessionId,
      sessionTitle: session.title,
      worldId: session.worldId,
      stationId: session.stationId,
      passPercent: session.passPercent,
      totalQuestions: total,
      correctAnswers: correct,
      percent: percent,
      stars: stars,
      results: List<QuestionResult>.unmodifiable(results),
      startedAt: startedAt,
      duration: duration,
      wrongByTopic: _countBy(results, (entry) => entry.topic),
      wrongBySubtopic: _countBy(results, (entry) => entry.subtopic),
      wrongByDifficulty: _countBy(results, (entry) => entry.difficulty.label),
    );
  }

  static Map<String, int> _countBy(
    List<QuestionResult> results,
    String? Function(QuestionResult entry) selector,
  ) {
    final counts = <String, int>{};
    for (final result in results) {
      if (result.correct) {
        continue;
      }
      final key = selector(result) ?? 'unknown';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }
}
