import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/quiz/application/quiz_controller.dart';
import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/results/results_screen.dart';
import 'package:bioquest/features/quiz/widgets/mcq_question.dart';
import 'package:bioquest/features/quiz/widgets/msq_question.dart';
import 'package:bioquest/features/quiz/widgets/tf_question.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';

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
        tileAsset: 'assets/backgrounds/bio_pattern_tile.png',
        tileOpacity: 0.12,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
    final mediaQuery = MediaQuery.of(context);
    final reduceMotion =
        mediaQuery.disableAnimations || mediaQuery.accessibleNavigation;
    final theme = Theme.of(context);
    final questionStyle =
        theme.textTheme.headlineSmall?.copyWith(
          fontSize: 22,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.4,
        ) ??
        const TextStyle(
          fontSize: 22,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        );
    final answerStyle =
        theme.textTheme.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.45,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ) ??
        const TextStyle(
          fontSize: 16,
          height: 1.45,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        );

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
        questionStyle: questionStyle,
        answerStyle: answerStyle,
        reduceMotion: reduceMotion,
      );
    } else if (question is TfQuestion) {
      questionWidget = TfQuestionWidget(
        question: question,
        selectedValue: quizState.selectedBool,
        submitted: quizState.submitted,
        onSelect: controller.selectTf,
        questionStyle: questionStyle,
        answerStyle: answerStyle,
        reduceMotion: reduceMotion,
      );
    } else if (question is MsqQuestion) {
      questionWidget = MsqQuestionWidget(
        question: question,
        selectedIndices: quizState.selectedIndices,
        submitted: quizState.submitted,
        onToggle: controller.toggleMsq,
        questionStyle: questionStyle,
        answerStyle: answerStyle,
        reduceMotion: reduceMotion,
      );
    } else {
      questionWidget = Center(
        child: Text('Unknown question type "${question.runtimeType}".'),
      );
    }

    final hasFiftyFifty = progress.boosters.fiftyFifty > 0;
    final canUseFiftyFifty =
        question is McqQuestion &&
        quizState.hiddenOptions.isEmpty &&
        hasFiftyFifty;

    final questionCount = session.questions.length;
    final progressValue = (quizState.questionIndex + 1) / questionCount;
    final latestResult = quizState.latestResult;
    final hasResult = quizState.submitted && latestResult != null;
    final resultAccent = latestResult?.correct == true
        ? const Color(0xFF7CF3D8)
        : const Color(0xFFFF6B6B);
    final resultGradient = latestResult?.correct == true
        ? AppTheme.unlockedStationGradient
        : AppTheme.failureGradient;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Q${quizState.questionIndex + 1}',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                height: 0.9,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'of $questionCount',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _CandyProgressBar(value: progressValue),
        const SizedBox(height: 10),
        _QuizMetaRow(
          passPercent: session.passPercent,
          questionCount: questionCount,
        ),
        const SizedBox(height: 10),
        _BoostersRow(
          hintCount: progress.boosters.hints,
          fiftyFiftyCount: progress.boosters.fiftyFifty,
          hintUsed: quizState.hintUsed,
          canUseFiftyFifty: canUseFiftyFifty,
          onHint: () async {
            final spent = await ref
                .read(progressControllerProvider.notifier)
                .spendBooster(BoosterType.hint);
            if (spent) {
              controller.useHint();
            }
          },
          onFiftyFifty: () async {
            final spent = await ref
                .read(progressControllerProvider.notifier)
                .spendBooster(BoosterType.fiftyFifty);
            if (spent) {
              controller.useFiftyFifty();
            }
          },
        ),
        const SizedBox(height: 14),
        Expanded(
          child: BioCandyPanel(
            padding: EdgeInsets.zero,
            borderColor: Colors.white.withValues(alpha: 0.45),
            gradient: AppTheme.panelSurfaceGradient,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: DefaultTextStyle(
                style: answerStyle,
                child: questionWidget,
              ),
            ),
          ),
        ),
        if (quizState.hintText != null) ...[
          const SizedBox(height: 12),
          BioCandyPanel(
            gradient: AppTheme.worldInfoGradient,
            borderColor: Colors.white.withValues(alpha: 0.32),
            padding: const EdgeInsets.all(16),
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
        if (hasResult) ...[
          const SizedBox(height: 12),
          _ResultFeedbackCard(
            key: ValueKey(
              'feedback-${quizState.questionIndex}-${latestResult.correct}',
            ),
            result: latestResult,
          ),
          const SizedBox(height: 8),
          BioCandyPanel(
            gradient: resultGradient,
            borderColor: resultAccent.withValues(alpha: 0.55),
            padding: const EdgeInsets.all(16),
            child: Text(
              latestResult.explanation,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: CandyPillButton(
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

  static const _chipPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: _chipPadding,
          decoration: BoxDecoration(
            gradient: enabled ? AppTheme.worldInfoGradient : null,
            color: enabled ? null : Colors.white24,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: enabled ? 0.4 : 0.2),
              width: enabled ? 1.4 : 1.0,
            ),
            boxShadow: enabled ? [tokens.softShadow] : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                '$label $count',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoostersRow extends StatelessWidget {
  const _BoostersRow({
    required this.hintCount,
    required this.fiftyFiftyCount,
    required this.hintUsed,
    required this.canUseFiftyFifty,
    required this.onHint,
    required this.onFiftyFifty,
  });

  final int hintCount;
  final int fiftyFiftyCount;
  final bool hintUsed;
  final bool canUseFiftyFifty;
  final VoidCallback onHint;
  final VoidCallback onFiftyFifty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BioCandyPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Text(
            'Boosters',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _CandyBoosterButton(
                    icon: Icons.lightbulb_outline,
                    label: 'Hint',
                    count: hintCount,
                    enabled: !hintUsed && hintCount > 0,
                    onPressed: hintUsed || hintCount == 0 ? null : onHint,
                  ),
                  const SizedBox(width: 8),
                  _CandyBoosterButton(
                    icon: Icons.filter_2,
                    label: '50/50',
                    count: fiftyFiftyCount,
                    enabled: canUseFiftyFifty,
                    onPressed: canUseFiftyFifty ? onFiftyFifty : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizMetaRow extends StatelessWidget {
  const _QuizMetaRow({required this.passPercent, required this.questionCount});

  final double passPercent;
  final int questionCount;

  @override
  Widget build(BuildContext context) {
    return BioCandyPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: BioBadge(
              label: 'Pass',
              icon: Icons.biotech,
              value: '${passPercent.toStringAsFixed(0)}%',
              gradient: AppTheme.worldInfoGradient,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: BioBadge(
              label: 'Questions',
              icon: Icons.bubble_chart,
              value: '$questionCount',
              gradient: AppTheme.unlockedStationGradient,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
          ),
        ],
      ),
    );
  }
}

class _CandyProgressBar extends StatelessWidget {
  const _CandyProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: clamped,
        child: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.candyPulseGradient,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.35),
                blurRadius: 8,
                spreadRadius: 0.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultFeedbackCard extends StatelessWidget {
  const _ResultFeedbackCard({super.key, required this.result});

  final QuestionResult result;

  @override
  Widget build(BuildContext context) {
    final isCorrect = result.correct;
    final glowColor = isCorrect ? Colors.greenAccent : Colors.redAccent;
    final gradient = LinearGradient(
      colors: isCorrect
          ? [
              Colors.greenAccent.withValues(alpha: 0.55),
              Colors.greenAccent.withValues(alpha: 0.22),
            ]
          : [
              Colors.redAccent.withValues(alpha: 0.7),
              Colors.redAccent.withValues(alpha: 0.3),
            ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.94, end: 1.0),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white24),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withValues(alpha: 0.35 * value),
                  blurRadius: 18 * value,
                  spreadRadius: 1.2 * value,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.cancel,
            color: Colors.white,
          ),
          const SizedBox(width: 12),
          Text(
            isCorrect ? 'Correct' : 'Incorrect',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
