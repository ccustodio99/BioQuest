import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';

@immutable
class QuizState {
  const QuizState({
    required this.session,
    required this.startedAt,
    this.questionIndex = 0,
    this.selectedIndices = const {},
    this.selectedBool,
    this.submitted = false,
    this.latestResult,
    this.answers = const [],
    this.hiddenOptions = const {},
    this.hintUsed = false,
    this.hintText,
  });

  final QuizSession session;
  final DateTime startedAt;
  final int questionIndex;
  final Set<int> selectedIndices;
  final bool? selectedBool;
  final bool submitted;
  final QuestionResult? latestResult;
  final List<QuestionResult> answers;
  final Set<int> hiddenOptions;
  final bool hintUsed;
  final String? hintText;

  Question get currentQuestion => session.questions[questionIndex];

  bool get isLastQuestion => questionIndex == session.questions.length - 1;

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
      session: session,
      results: answers,
      startedAt: startedAt,
      duration: DateTime.now().difference(startedAt),
    );
  }

  QuizState copyWith({
    QuizSession? session,
    DateTime? startedAt,
    int? questionIndex,
    Set<int>? selectedIndices,
    bool? selectedBool,
    bool? submitted,
    QuestionResult? latestResult,
    List<QuestionResult>? answers,
    Set<int>? hiddenOptions,
    bool? hintUsed,
    String? hintText,
  }) {
    return QuizState(
      session: session ?? this.session,
      startedAt: startedAt ?? this.startedAt,
      questionIndex: questionIndex ?? this.questionIndex,
      selectedIndices: selectedIndices ?? this.selectedIndices,
      selectedBool: selectedBool ?? this.selectedBool,
      submitted: submitted ?? this.submitted,
      latestResult: latestResult,
      answers: answers ?? this.answers,
      hiddenOptions: hiddenOptions ?? this.hiddenOptions,
      hintUsed: hintUsed ?? this.hintUsed,
      hintText: hintText ?? this.hintText,
    );
  }
}

class QuizController extends Notifier<QuizState> {
  QuizController(this.session);

  final QuizSession session;

  @override
  QuizState build() {
    return QuizState(session: session, startedAt: DateTime.now());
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
      difficulty: question.difficulty,
      topic: question.topic,
      subtopic: question.subtopic,
      cognitive: question.cognitive,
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
      hiddenOptions: const {},
      hintUsed: false,
      hintText: null,
    );
  }

  void useHint() {
    if (state.submitted) return;
    if (state.hintUsed) return;
    final hint = _resolveHint(state.currentQuestion);
    state = state.copyWith(hintUsed: true, hintText: hint);
  }

  void useFiftyFifty() {
    if (state.submitted) return;
    if (state.hiddenOptions.isNotEmpty) return;
    final question = state.currentQuestion;
    if (question is! McqQuestion || question.options.length <= 2) {
      return;
    }

    final incorrect = <int>[];
    for (var index = 0; index < question.options.length; index++) {
      if (index != question.answerIndex) {
        incorrect.add(index);
      }
    }

    if (incorrect.length <= 1) {
      return;
    }

    incorrect.shuffle(_boostRandom());
    final hidden = incorrect.take(2).toSet();
    state = state.copyWith(hiddenOptions: hidden);
  }

  Random _boostRandom() {
    return Random(state.startedAt.millisecondsSinceEpoch + state.questionIndex);
  }

  String _resolveHint(Question question) {
    final hint = question.hint;
    if (hint != null && hint.isNotEmpty) {
      return hint;
    }

    final microLesson = state.session.microLesson;
    if (microLesson != null && microLesson.bullets.isNotEmpty) {
      return microLesson.bullets.first;
    }

    return 'Focus on the key idea before choosing your answer.';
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

final quizControllerProvider = NotifierProvider.autoDispose
    .family<QuizController, QuizState, QuizSession>(
      (session) => QuizController(session),
    );
