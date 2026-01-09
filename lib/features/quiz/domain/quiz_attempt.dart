import 'package:bioquest/features/progress/domain/progress.dart';

class QuestionResult {
  const QuestionResult({
    required this.questionId,
    required this.prompt,
    required this.correct,
    required this.explanation,
    required this.type,
    required this.correctAnswer,
  });

  final String questionId;
  final String prompt;
  final bool correct;
  final String explanation;
  final String type;
  final String correctAnswer;
}

class QuizAttempt {
  const QuizAttempt({
    required this.stationId,
    required this.stationTitle,
    required this.passPercent,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.percent,
    required this.stars,
    required this.results,
  });

  final String stationId;
  final String stationTitle;
  final double passPercent;
  final int totalQuestions;
  final int correctAnswers;
  final double percent;
  final int stars;
  final List<QuestionResult> results;

  QuizAttempt copyWith({List<QuestionResult>? results}) {
    return QuizAttempt(
      stationId: stationId,
      stationTitle: stationTitle,
      passPercent: passPercent,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      percent: percent,
      stars: stars,
      results: results ?? this.results,
    );
  }

  factory QuizAttempt.fromState({
    required String stationId,
    required String stationTitle,
    required double passPercent,
    required List<QuestionResult> results,
  }) {
    final total = results.length;
    final correct = results.where((entry) => entry.correct).length;
    final percent = total == 0 ? 0.0 : (correct / total) * 100;
    final stars = ProgressState.starsFor(percent, passPercent);
    return QuizAttempt(
      stationId: stationId,
      stationTitle: stationTitle,
      passPercent: passPercent,
      totalQuestions: total,
      correctAnswers: correct,
      percent: percent,
      stars: stars,
      results: List<QuestionResult>.unmodifiable(results),
    );
  }
}
