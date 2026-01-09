import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/question_difficulty.dart';
import 'package:bioquest/features/content/domain/question_selection.dart';
import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';

class DailyChallengeScreen extends ConsumerWidget {
  const DailyChallengeScreen({super.key});

  static const routeName = '/daily_challenge';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldState = ref.watch(worldProvider);
    final progress =
        ref.watch(progressControllerProvider).asData?.value ??
        ProgressState.empty;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Challenge')),
      body: worldState.when(
        data: (world) {
          final today = DateTime.now();
          final seed = _seedForDate(today);
          final pool = world.stations
              .expand((station) => station.questions)
              .toList(growable: false);
          final totalQuestions = min(5, pool.length);

          final selectionRule = QuestionSelectionRule(
            totalQuestions: totalQuestions,
            difficultyWeights: const {
              QuestionDifficulty.easy: 50,
              QuestionDifficulty.medium: 30,
              QuestionDifficulty.hard: 20,
            },
          );

          List<Question> questions;
          try {
            questions = selectionRule.selectQuestions(pool, seed: seed);
          } catch (_) {
            final shuffled = List<Question>.from(pool)..shuffle(Random(seed));
            questions = shuffled.take(totalQuestions).toList(growable: false);
          }

          final session = QuizSession.dailyChallenge(
            world: world,
            questions: questions,
            date: today,
          );

          final rewardAvailable = progress.dailyChallenge.isRewardAvailable(
            _dateKey(today),
          );

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  world.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Answer $totalQuestions questions from today\'s pool.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reward',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          rewardAvailable
                              ? 'Complete today\'s challenge to earn 1 Hint and 1 50/50.'
                              : 'You already claimed today\'s reward.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: totalQuestions == 0
                        ? null
                        : () {
                            Navigator.of(context).pushReplacementNamed(
                              QuizScreen.routeName,
                              arguments: session,
                            );
                          },
                    child: const Text('Start Daily Challenge'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Unable to load challenge: $error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  int _seedForDate(DateTime date) {
    return date.year * 10000 + date.month * 100 + date.day;
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
