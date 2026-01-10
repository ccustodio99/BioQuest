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
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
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
        tileAsset: 'assets/backgrounds/bio_pattern_tile.png',
        tileOpacity: 0.1,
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

              final theme = Theme.of(context);
              final streakLabel = activeStreak > 0 ? '$activeStreak' : '0';
              final streakSummary = activeStreak > 0
                  ? 'Current streak: $activeStreak day${activeStreak == 1 ? '' : 's'}.'
                  : 'Start a streak by completing today\'s challenge.';

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BioCandyPanel(
                      gradient: AppTheme.stationCardGradient,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.bubble_chart,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Today\'s Trail',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            world.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Answer $totalQuestions questions from today\'s ${world.title} pool.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              BioBadge(
                                label: 'Questions',
                                value: '$totalQuestions',
                                icon: Icons.quiz,
                                gradient: AppTheme.unlockedStationGradient,
                              ),
                              BioBadge(
                                label: 'Streak',
                                value: streakLabel,
                                icon: Icons.local_fire_department,
                                gradient: AppTheme.worldInfoGradient,
                                inverse: activeStreak == 0,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            streakSummary,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BioCandyPanel(
                      gradient: AppTheme.unlockedStationGradient,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: Colors.white,
                                size: 24,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Reward',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            rewardAvailable
                                ? 'Complete today\'s challenge to earn ${rewardPreview.hints} Hint${rewardPreview.hints == 1 ? '' : 's'} and ${rewardPreview.fiftyFifty} 50/50${rewardPreview.fiftyFifty == 1 ? '' : 's'}.'
                                : 'You already claimed today\'s reward for this world.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Opacity(
                                opacity: rewardAvailable ? 1 : 0.65,
                                child: BioBadge(
                                  label: 'Hints',
                                  value: '${rewardPreview.hints}',
                                  icon: Icons.lightbulb_outline,
                                  gradient: AppTheme.worldInfoGradient,
                                ),
                              ),
                              Opacity(
                                opacity: rewardAvailable ? 1 : 0.65,
                                child: BioBadge(
                                  label: '50/50',
                                  value: '${rewardPreview.fiftyFifty}',
                                  icon: Icons.filter_2,
                                  gradient: AppTheme.stationCardGradient,
                                ),
                              ),
                            ],
                          ),
                          if (rewardAvailable &&
                              (rewardPreview.hints > 1 ||
                                  rewardPreview.fiftyFifty > 1))
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Streak bonus applied!',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: CandyPillButton(
                        label: 'Start Daily Challenge',
                        icon: Icons.play_arrow,
                        onPressed: totalQuestions == 0
                            ? null
                            : () {
                                Navigator.of(context).pushReplacementNamed(
                                  QuizScreen.routeName,
                                  arguments: session,
                                );
                              },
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
