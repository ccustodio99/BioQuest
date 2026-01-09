import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/quiz/application/quiz_controller.dart';
import 'package:bioquest/features/results/results_screen.dart';
import 'package:bioquest/features/quiz/widgets/mcq_question.dart';
import 'package:bioquest/features/quiz/widgets/msq_question.dart';
import 'package:bioquest/features/quiz/widgets/tf_question.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.stationId});

  static const routeName = '/quiz';

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: worldAsync.when(
        data: (world) {
          final station = world.stations.firstWhere(
            (entry) => entry.id == stationId,
            orElse: () => throw StateError('Station "$stationId" not found.'),
          );
          final quizState = ref.watch(quizControllerProvider(station));
          final controller = ref.read(quizControllerProvider(station).notifier);

          final question = quizState.currentQuestion;

          Widget questionWidget;
          if (question is McqQuestion) {
            questionWidget = McqQuestionWidget(
              question: question,
              selectedIndex: quizState.selectedIndices.isEmpty
                  ? null
                  : quizState.selectedIndices.first,
              submitted: quizState.submitted,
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

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  'Question ${quizState.questionIndex + 1} of ${station.questions.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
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
                        quizState.latestResult!.correct
                            ? 'Correct'
                            : 'Incorrect',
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
                            ? (quizState.isLastQuestion
                                  ? 'Finish'
                                  : 'Next Question')
                            : 'Submit',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            'Unable to load quiz: ${error.toString()}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
