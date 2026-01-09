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
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/candy_action_button.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.session});

  static const routeName = '/quiz';

  final QuizSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(session.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: CandyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: _QuizBody(session: session),
          ),
        ),
      ),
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

    final questionCount = session.questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Text(
          'Question ${quizState.questionIndex + 1} of $questionCount',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pass ${session.passPercent.toStringAsFixed(0)}%',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
            Text(
              '$questionCount questions',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: (quizState.questionIndex + 1) / questionCount,
            minHeight: 8,
            backgroundColor: Colors.white24,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _CandyBoosterButton(
              icon: Icons.lightbulb_outline,
              label: 'Hint',
              count: progress.boosters.hints,
              enabled: !quizState.hintUsed && hasHint,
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
            ),
            _CandyBoosterButton(
              icon: Icons.filter_2,
              label: '50/50',
              count: progress.boosters.fiftyFifty,
              enabled: canUseFiftyFifty,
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
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                  Theme.of(context).colorScheme.surfaceContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 25,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -30,
                  right: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: AppTheme.unlockedStationGradient,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -28,
                  left: -24,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: AppTheme.pageGradient,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: DefaultTextStyle(
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    child: questionWidget,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (quizState.hintText != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.worldInfoGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    quizState.hintText!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (quizState.submitted && quizState.latestResult != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: quizState.latestResult!.correct
                    ? [
                        Colors.greenAccent.withOpacity(0.6),
                        Colors.greenAccent.withOpacity(0.25),
                      ]
                    : [
                        Colors.redAccent.withOpacity(0.8),
                        Colors.redAccent.withOpacity(0.35),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  quizState.latestResult!.correct
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Text(
                  quizState.latestResult!.correct ? 'Correct' : 'Incorrect',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            quizState.latestResult!.explanation,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: CandyActionButton(
            label: quizState.submitted
                ? (quizState.isLastQuestion ? 'Finish' : 'Next Question')
                : 'Submit',
            icon: quizState.submitted ? Icons.arrow_forward : Icons.send,
            onPressed: quizState.submitted
                ? () {
                    if (quizState.isLastQuestion) {
                      final attempt = controller.buildAttempt();
                      Navigator.of(
                        context,
                      ).pushNamed(ResultsScreen.routeName, arguments: attempt);
                    } else {
                      controller.nextQuestion();
                    }
                  }
                : (quizState.canSubmit ? controller.submit : null),
          ),
        ),
      ],
    );
  }
}

class _CandyBoosterButton extends StatelessWidget {
  const _CandyBoosterButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.enabled,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool enabled;
  final VoidCallback? onPressed;

  static const _chipPadding = EdgeInsets.symmetric(horizontal: 18, vertical: 8);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: _chipPadding,
          decoration: BoxDecoration(
            gradient: enabled ? AppTheme.worldInfoGradient : null,
            color: enabled ? null : Colors.white24,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                '$label ($count)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
