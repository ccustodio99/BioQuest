import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/quiz/application/quiz_controller.dart';
import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/results/results_screen.dart';
import 'package:bioquest/features/quiz/widgets/mcq_question.dart';
import 'package:bioquest/features/quiz/widgets/msq_question.dart';
import 'package:bioquest/features/quiz/widgets/tf_question.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.session});

  static const routeName = '/quiz';

  final QuizSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(session.title)),
      body: _QuizBody(session: session),
    );
  }
}

class _QuizBody extends ConsumerWidget {
  const _QuizBody({required this.session});

  final QuizSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizControllerProvider(session));
    final controller = ref.read(quizControllerProvider(session).notifier);
    final progressState = ref.watch(progressControllerProvider);
    final progress = progressState.asData?.value ?? ProgressState.empty;
    final question = quizState.currentQuestion;

    Widget questionWidget;
    if (question is McqQuestion) {
      questionWidget = McqQuestionWidget(
        question: question,
        selectedIndex: quizState.selectedIndices.isEmpty
            ? null
            : quizState.selectedIndices.first,
        submitted: quizState.submitted,
        hiddenOptions: quizState.hiddenOptions,
        onSelect: controller.selectMcq,
      );
    } else if (question is TfQuestion) {
      questionWidget = TfQuestionWidget(
        question: question,
        selectedValue: quizState.selectedBool,
        submitted: quizState.submitted,
        onSelect: controller.selectTf,
      );
    } else if (question is MsqQuestion) {
      questionWidget = MsqQuestionWidget(
        question: question,
        selectedIndices: quizState.selectedIndices,
        submitted: quizState.submitted,
        onToggle: controller.toggleMsq,
      );
    } else {
      questionWidget = Center(
        child: Text('Unknown question type "${question.runtimeType}".'),
      );
    }

    final hasHint = progress.boosters.hints > 0;
    final hasFiftyFifty = progress.boosters.fiftyFifty > 0;
    final canUseFiftyFifty =
        question is McqQuestion &&
        quizState.hiddenOptions.isEmpty &&
        hasFiftyFifty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Question ${quizState.questionIndex + 1} of ${session.questions.length}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: quizState.hintUsed || !hasHint
                    ? null
                    : () async {
                        final spent = await ref
                            .read(progressControllerProvider.notifier)
                            .spendBooster(BoosterType.hint);
                        if (spent) {
                          controller.useHint();
                        }
                      },
                icon: const Icon(Icons.lightbulb_outline),
                label: Text('Hint (${progress.boosters.hints})'),
              ),
              OutlinedButton.icon(
                onPressed: canUseFiftyFifty
                    ? () async {
                        final spent = await ref
                            .read(progressControllerProvider.notifier)
                            .spendBooster(BoosterType.fiftyFifty);
                        if (spent) {
                          controller.useFiftyFifty();
                        }
                      }
                    : null,
                icon: const Icon(Icons.filter_2),
                label: Text('50/50 (${progress.boosters.fiftyFifty})'),
              ),
            ],
          ),
          if (quizState.hintText != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(quizState.hintText!)),
                  ],
                ),
              ),
            ),
          ],
          const Divider(height: 32),
          Expanded(child: SingleChildScrollView(child: questionWidget)),
          if (quizState.submitted && quizState.latestResult != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  quizState.latestResult!.correct
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: quizState.latestResult!.correct
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Text(
                  quizState.latestResult!.correct ? 'Correct' : 'Incorrect',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              quizState.latestResult!.explanation,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: quizState.submitted
                    ? () async {
                        if (quizState.isLastQuestion) {
                          final attempt = controller.buildAttempt();
                          Navigator.of(context).pushNamed(
                            ResultsScreen.routeName,
                            arguments: attempt,
                          );
                        } else {
                          controller.nextQuestion();
                        }
                      }
                    : (quizState.canSubmit ? controller.submit : null),
                child: Text(
                  quizState.submitted
                      ? (quizState.isLastQuestion ? 'Finish' : 'Next Question')
                      : 'Submit',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
