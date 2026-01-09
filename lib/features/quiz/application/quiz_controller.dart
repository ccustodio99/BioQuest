import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';

@immutable
class QuizState {
  const QuizState({
    required this.station,
    this.questionIndex = 0,
    this.selectedIndices = const {},
    this.selectedBool,
    this.submitted = false,
    this.latestResult,
    this.answers = const [],
  });

  final Station station;
  final int questionIndex;
  final Set<int> selectedIndices;
  final bool? selectedBool;
  final bool submitted;
  final QuestionResult? latestResult;
  final List<QuestionResult> answers;

  Question get currentQuestion => station.questions[questionIndex];

  bool get isLastQuestion => questionIndex == station.questions.length - 1;

  bool get hasSelection {
    final question = currentQuestion;
    if (question is TfQuestion) {
      return selectedBool != null;
    }
    return selectedIndices.isNotEmpty;
  }

  bool get canSubmit => !submitted && hasSelection;

  int get correctCount => answers.where((entry) => entry.correct).length;

  QuizAttempt buildAttempt() {
    return QuizAttempt.fromState(
      stationId: station.id,
      stationTitle: station.title,
      passPercent: station.passPercent,
      results: answers,
    );
  }

  QuizState copyWith({
    Station? station,
    int? questionIndex,
    Set<int>? selectedIndices,
    bool? selectedBool,
    bool? submitted,
    QuestionResult? latestResult,
    List<QuestionResult>? answers,
  }) {
    return QuizState(
      station: station ?? this.station,
      questionIndex: questionIndex ?? this.questionIndex,
      selectedIndices: selectedIndices ?? this.selectedIndices,
      selectedBool: selectedBool ?? this.selectedBool,
      submitted: submitted ?? this.submitted,
      latestResult: latestResult,
      answers: answers ?? this.answers,
    );
  }
}

class QuizController extends AutoDisposeFamilyNotifier<QuizState, Station> {
  @override
  QuizState build(Station station) {
    return QuizState(station: station);
  }

  QuizAttempt buildAttempt() => state.buildAttempt();

  void selectMcq(int index) {
    if (state.submitted) return;
    state = state.copyWith(selectedIndices: {index}, selectedBool: null);
  }

  void toggleMsq(int index) {
    if (state.submitted) return;
    final updated = Set<int>.from(state.selectedIndices);
    if (updated.contains(index)) {
      updated.remove(index);
    } else {
      updated.add(index);
    }
    state = state.copyWith(selectedIndices: updated, selectedBool: null);
  }

  void selectTf(bool value) {
    if (state.submitted) return;
    state = state.copyWith(selectedBool: value, selectedIndices: const {});
  }

  void submit() {
    if (state.submitted) return;
    final question = state.currentQuestion;
    final graded = QuizGrader.grade(
      question: question,
      selectedIndices: state.selectedIndices,
      selectedBool: state.selectedBool,
    );

    if (graded == null) {
      return;
    }

    final result = QuestionResult(
      questionId: question.id,
      prompt: question.prompt,
      correct: graded,
      explanation: question.explanation,
      type: _questionTypeLabel(question),
      correctAnswer: _correctAnswerLabel(question),
    );

    final updatedAnswers = List<QuestionResult>.from(state.answers)
      ..add(result);

    state = state.copyWith(
      submitted: true,
      latestResult: result,
      answers: updatedAnswers,
    );
  }

  void nextQuestion() {
    if (!state.submitted || state.isLastQuestion) return;
    state = state.copyWith(
      questionIndex: state.questionIndex + 1,
      submitted: false,
      latestResult: null,
      selectedIndices: const {},
      selectedBool: null,
    );
  }

  String _questionTypeLabel(Question question) {
    if (question is McqQuestion) return 'mcq';
    if (question is TfQuestion) return 'tf';
    if (question is MsqQuestion) return 'msq';
    return 'unknown';
  }

  String _correctAnswerLabel(Question question) {
    if (question is McqQuestion) {
      return question.options[question.answerIndex];
    }

    if (question is TfQuestion) {
      return question.answerBool ? 'True' : 'False';
    }

    if (question is MsqQuestion) {
      final answers = question.answerIndices
          .map((index) => question.options[index])
          .join(', ');
      return answers;
    }

    return 'Unknown';
  }
}

class QuizGrader {
  QuizGrader._();

  static bool? grade({
    required Question question,
    required Set<int> selectedIndices,
    required bool? selectedBool,
  }) {
    if (question is McqQuestion) {
      return _gradeMcq(question, selectedIndices);
    }

    if (question is TfQuestion) {
      return _gradeTf(question, selectedBool);
    }

    if (question is MsqQuestion) {
      return _gradeMsq(question, selectedIndices);
    }

    return null;
  }

  static bool _gradeMcq(McqQuestion question, Set<int> selectedIndices) {
    if (selectedIndices.length != 1) return false;
    return selectedIndices.single == question.answerIndex;
  }

  static bool? _gradeTf(TfQuestion question, bool? selectedBool) {
    if (selectedBool == null) return null;
    return selectedBool == question.answerBool;
  }

  static bool _gradeMsq(MsqQuestion question, Set<int> selectedIndices) {
    final expected = Set<int>.from(question.answerIndices);
    final provided = Set<int>.from(selectedIndices);
    return expected.length == provided.length && provided.containsAll(expected);
  }
}

final quizControllerProvider =
    AutoDisposeNotifierProvider.family<QuizController, QuizState, Station>(
      QuizController.new,
    );
