import 'dart:math';

import 'package:bioquest/features/content/domain/question_difficulty.dart';
import 'package:bioquest/features/content/domain/questions.dart';

class QuestionSelectionRule {
  QuestionSelectionRule({
    required this.totalQuestions,
    required Map<QuestionDifficulty, double> difficultyWeights,
  }) : difficultyWeights = Map<QuestionDifficulty, double>.unmodifiable(
         difficultyWeights,
       );

  final int totalQuestions;
  final Map<QuestionDifficulty, double> difficultyWeights;

  factory QuestionSelectionRule.fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('questionSelection must be a map.');
    }

    final total = raw['total'];
    if (total is! int || total <= 0) {
      throw const FormatException(
        'questionSelection.total must be a positive integer.',
      );
    }

    final difficulty = raw['difficulty'];
    if (difficulty is! Map<String, dynamic> || difficulty.isEmpty) {
      throw const FormatException(
        'questionSelection.difficulty must be a non-empty map.',
      );
    }

    final weights = <QuestionDifficulty, double>{};
    for (final entry in difficulty.entries) {
      final key = entry.key;
      final value = entry.value;
      if (value is! num || value < 0) {
        throw FormatException(
          'questionSelection.difficulty "$key" must be a non-negative number.',
        );
      }
      final difficultyKey = QuestionDifficultyParsing.parse(key);
      weights[difficultyKey] = value.toDouble();
    }

    final sum = weights.values.fold<double>(0, (acc, value) => acc + value);
    if (sum <= 0) {
      throw const FormatException(
        'questionSelection.difficulty must sum to a value greater than 0.',
      );
    }

    return QuestionSelectionRule(
      totalQuestions: total,
      difficultyWeights: weights,
    );
  }

  Map<QuestionDifficulty, int> computeCounts() {
    final sum = difficultyWeights.values.fold<double>(
      0,
      (acc, value) => acc + value,
    );
    final counts = <QuestionDifficulty, int>{};
    final remainders = <QuestionDifficulty, double>{};
    var allocated = 0;

    for (final difficulty in QuestionDifficulty.values) {
      final weight = difficultyWeights[difficulty] ?? 0.0;
      final exact = sum == 0 ? 0.0 : (weight / sum) * totalQuestions;
      final count = exact.floor();
      counts[difficulty] = count;
      remainders[difficulty] = exact - count;
      allocated += count;
    }

    var remaining = totalQuestions - allocated;
    if (remaining > 0) {
      final ordered = QuestionDifficulty.values.toList()
        ..sort((a, b) => (remainders[b] ?? 0).compareTo(remainders[a] ?? 0));
      var index = 0;
      while (remaining > 0) {
        final difficulty = ordered[index % ordered.length];
        counts[difficulty] = (counts[difficulty] ?? 0) + 1;
        remaining -= 1;
        index += 1;
      }
    }

    return counts;
  }

  List<Question> selectQuestions(List<Question> pool, {int? seed}) {
    final random = Random(seed);
    final counts = computeCounts();
    final grouped = <QuestionDifficulty, List<Question>>{
      for (final difficulty in QuestionDifficulty.values) difficulty: [],
    };

    for (final question in pool) {
      grouped[question.difficulty]!.add(question);
    }

    final selected = <Question>[];
    for (final difficulty in QuestionDifficulty.values) {
      final items = List<Question>.from(grouped[difficulty]!)..shuffle(random);
      final count = counts[difficulty] ?? 0;
      if (items.length < count) {
        throw StateError(
          'Not enough ${difficulty.label} questions to satisfy selection.',
        );
      }
      selected.addAll(items.take(count));
    }

    selected.shuffle(random);
    return List<Question>.unmodifiable(selected);
  }
}
