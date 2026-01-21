import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/questions.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/world_map_models.dart';
import 'package:bioquest/features/map/world_map_theme.dart';
import 'package:bioquest/features/map/widgets/world_map_header_hud.dart'
    show WorldMapProgressBar, WorldMapStatCard;
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/shared/widgets/background_scrim.dart';
import 'package:bioquest/shared/widgets/candy_background.dart'
    show PositionedCandySpark, PositionedGlowingOrb;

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
      body: BackgroundScrim(
        gradient: worldMapBackgroundGradient,
        backgroundOpacity: 0.0,
        scrimOpacity: 0.42,
        vignetteOpacity: 0.52,
        decorations: const _DailyChallengeDecorations(),
        child: SafeArea(
          child: worldState.when(
            data: (world) {
              final today = DateTime.now();
              final pool = world.stations
                  .expand((station) => station.questions)
                  .toList(growable: false);
              final totalQuestions = min(5, pool.length);
              final questions = _dailyQuestionsForDate(
                pool,
                totalQuestions,
                today,
              );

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
              final summary = WorldMapProgressSummary.from(
                world: world,
                progress: progress,
              );
              final zones = resolveZoneDefinitions(world);
              final currentZone = currentZoneForProgress(
                world,
                progress,
                zones,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BioCandyPanel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WorldMapProgressBar(value: summary.completionRatio),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CandyIconButton(
                                icon: Icons.arrow_back_ios_new,
                                tooltip: 'Back',
                                size: 40,
                                onPressed: () {
                                  Navigator.of(context).maybePop();
                                },
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daily Challenge',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      world.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(color: Colors.white),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      world.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              BioBadge(
                                label: 'Current Zone',
                                value: currentZone.label,
                                icon: Icons.map_outlined,
                                gradient: LinearGradient(
                                  colors: [
                                    currentZone.color.withOpacity(0.85),
                                    currentZone.color.withOpacity(0.3),
                                  ],
                                ),
                              ),
                              BioBadge(
                                label: 'Completion',
                                value: '${summary.progressPercent}%',
                                icon: Icons.auto_graph,
                                gradient: AppTheme.worldInfoGradient,
                              ),
                              BioBadge(
                                label: 'Streak',
                                value: streakLabel,
                                icon: Icons.local_fire_department,
                                gradient: AppTheme.primaryCtaGradient,
                                inverse: activeStreak == 0,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              WorldMapStatCard(
                                size: 72,
                                label: 'Stars',
                                value: summary.totalStars.toString(),
                                helper:
                                    '${summary.totalStars}/${summary.maxStars}',
                                accent: const Color(0xFFFFD770),
                                asset:
                                    'assets/sprites/unit_metabolism/atp_token_gem.png',
                              ),
                              const SizedBox(width: 12),
                              WorldMapStatCard(
                                size: 72,
                                label: 'Stations',
                                value: summary.completedCount.toString(),
                                helper:
                                    '${summary.completedCount}/${summary.totalStations}',
                                accent: const Color(0xFF7CF3D8),
                                asset:
                                    'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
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
                            'Answer $totalQuestions questions from today\'s ${world.title} pool.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 14),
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

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

final DateTime _dailyChallengeEpoch = DateTime.utc(2024, 1, 1);

List<Question> _dailyQuestionsForDate(
  List<Question> pool,
  int totalQuestions,
  DateTime date,
) {
  if (totalQuestions <= 0 || pool.isEmpty) {
    return const [];
  }
  final ordered = List<Question>.unmodifiable(pool);
  final start = _dailyChallengeStartIndex(date, ordered.length);
  final selected = List<Question>.generate(
    totalQuestions,
    (index) => ordered[(start + index) % ordered.length],
  );
  return List<Question>.unmodifiable(selected);
}

int _dailyChallengeStartIndex(DateTime date, int poolLength) {
  if (poolLength <= 0) {
    return 0;
  }
  final truncated = DateTime(date.year, date.month, date.day);
  final daysSinceEpoch = truncated.difference(_dailyChallengeEpoch).inDays;
  final normalized = daysSinceEpoch >= 0 ? daysSinceEpoch : 0;
  return normalized % poolLength;
}

class _DailyChallengeDecorations extends StatelessWidget {
  const _DailyChallengeDecorations();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: const [
        PositionedGlowingOrb(
          alignment: Alignment(-0.85, -0.35),
          size: 140,
          color: Color(0xFFE7B4FF),
          blur: 28,
        ),
        PositionedGlowingOrb(
          alignment: Alignment(0.8, -0.6),
          size: 120,
          color: Color(0xFF6BF2CC),
          blur: 32,
        ),
        PositionedGlowingOrb(
          alignment: Alignment(0.4, 0.7),
          size: 180,
          color: Color(0xFFFFC365),
          blur: 38,
        ),
        PositionedCandySpark(
          alignment: Alignment(-0.2, -0.1),
          size: 34,
          opacity: 0.4,
        ),
        PositionedCandySpark(
          alignment: Alignment(0.6, 0.25),
          size: 26,
          opacity: 0.35,
        ),
        PositionedCandySpark(
          alignment: Alignment(0.1, 0.8),
          size: 28,
          opacity: 0.3,
        ),
      ],
    );
  }
}
