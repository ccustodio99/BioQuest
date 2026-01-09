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
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';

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
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Daily Challenge')),
      body: CandyBackground(
        child: SafeArea(
          child: worldState.when(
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
                final shuffled = List<Question>.from(pool)
                  ..shuffle(Random(seed));
                questions = shuffled
                    .take(totalQuestions)
                    .toList(growable: false);
              }

              final session = QuizSession.dailyChallenge(
                world: world,
                questions: questions,
                date: today,
              );

              final todayKey = _dateKey(today);
              final rewardAvailable = progress.dailyChallenge.isRewardAvailable(
                world.worldId,
                todayKey,
              );
              final rewardPreview = progress.dailyChallenge.rewardForCompletion(
                worldId: world.worldId,
                todayKey: todayKey,
              );
              final activeStreak = progress.dailyChallenge.activeStreak(
                todayKey,
              );

              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      world.title,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Answer $totalQuestions questions from today\'s ${world.title} pool.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activeStreak > 0
                          ? 'Current streak: $activeStreak day${activeStreak == 1 ? '' : 's'}.'
                          : 'Start a streak by completing today\'s challenge.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.unlockedStationGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Reward',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            rewardAvailable
                                ? 'Complete today\'s challenge to earn ${rewardPreview.hints} Hint${rewardPreview.hints == 1 ? '' : 's'} and ${rewardPreview.fiftyFifty} 50/50${rewardPreview.fiftyFifty == 1 ? '' : 's'}.'
                                : 'You already claimed today\'s reward for this world.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                          if (rewardAvailable &&
                              (rewardPreview.hints > 1 ||
                                  rewardPreview.fiftyFifty > 1))
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Streak bonus applied!',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                        ],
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
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Start Daily Challenge'),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Unable to load challenge: $error',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ),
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
