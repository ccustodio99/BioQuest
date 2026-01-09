import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/candy_chip.dart';
import 'package:bioquest/shared/widgets/candy_action_button.dart';
import 'package:bioquest/widgets/micro_lesson_card.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.attempt});

  static const routeName = '/results';

  final QuizAttempt attempt;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  bool _applied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_applied) return;
      _applied = true;
      unawaited(
        ref
            .read(progressControllerProvider.notifier)
            .applyAttempt(attempt: widget.attempt),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final worldState = ref.watch(worldProvider);
    final progressState = ref.watch(progressControllerProvider);
    final progress = progressState.asData?.value ?? ProgressState.empty;
    final world = worldState.asData?.value;
    Station? station;
    if (world != null && widget.attempt.stationId != null) {
      for (final entry in world.stations) {
        if (entry.id == widget.attempt.stationId) {
          station = entry;
          break;
        }
      }
    }
    final canRetryStation = station != null && world != null;
    final wrongQuestions = widget.attempt.results
        .where((result) => !result.correct)
        .toList(growable: false);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Results')),
      body: CandyBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildScoreCard(context),
                const SizedBox(height: 18),
                if (station != null) ...[
                  MicroLessonCard(microLesson: station.microLesson),
                  const SizedBox(height: 18),
                ],
                Text(
                  'Review',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                if (wrongQuestions.isEmpty)
                  Center(
                    child: Text(
                      'Great job! No incorrect answers.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: wrongQuestions.length,
                    itemBuilder: (context, index) {
                      final result = wrongQuestions[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppTheme.worldInfoGradient,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result.prompt,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Correct answer: ${result.correctAnswer}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white70),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              result.explanation,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.white60),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 12),
                if (worldState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Unable to determine next station: ${worldState.error}.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.redAccent),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: CandyActionButton(
                        label: 'Retry',
                        icon: Icons.refresh,
                        onPressed:
                            widget.attempt.sessionType ==
                                QuizSessionType.dailyChallenge
                            ? () {
                                Navigator.of(context).pushReplacementNamed(
                                  DailyChallengeScreen.routeName,
                                );
                              }
                            : (canRetryStation
                                  ? () {
                                      final retryWorld = world;
                                      final retryStation = station!;
                                      final session = QuizSession.fromStation(
                                        retryWorld,
                                        retryStation,
                                        seed: DateTime.now()
                                            .millisecondsSinceEpoch,
                                      );
                                      Navigator.of(
                                        context,
                                      ).pushReplacementNamed(
                                        QuizScreen.routeName,
                                        arguments: session,
                                      );
                                    }
                                  : null),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CandyActionButton(
                        label: 'Back to Map',
                        icon: Icons.map,
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            MapScreen.routeName,
                            (route) => false,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildContinueButton(
                  context: context,
                  worldState: worldState,
                  progress: progress,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(BuildContext context) {
    final theme = Theme.of(context);
    final passed = widget.attempt.percent >= widget.attempt.passPercent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.stationCardGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.attempt.sessionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${widget.attempt.percent.toStringAsFixed(1)}%',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                passed ? 'Pass' : 'Fail',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: passed ? Colors.white : Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildStars(context, widget.attempt.stars),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              CandyChip(
                label: 'Result',
                icon: passed ? Icons.emoji_events : Icons.refresh,
                value: passed ? 'Success' : 'Retry',
              ),
              CandyChip(label: '${widget.attempt.stars}?', icon: Icons.star),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.attempt.correctAnswers} of ${widget.attempt.totalQuestions} correct',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildStars(BuildContext context, int count) {
    return Row(
      children: List.generate(3, (index) {
        final filled = index < count;
        return Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: filled
                ? AppTheme.unlockedStationGradient
                : AppTheme.lockedStationGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            filled ? Icons.star : Icons.star_border,
            size: 18,
            color: Colors.white,
          ),
        );
      }),
    );
  }

  Widget _buildContinueButton({
    required BuildContext context,
    required AsyncValue<World> worldState,
    required ProgressState progress,
  }) {
    if (widget.attempt.sessionType != QuizSessionType.station ||
        worldState.hasError ||
        widget.attempt.stationId == null) {
      return const SizedBox.shrink();
    }

    final world = worldState.asData?.value;
    if (world == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final currentIndex = world.stations.indexWhere(
      (station) => station.id == widget.attempt.stationId,
    );
    if (currentIndex == -1 || currentIndex == world.stations.length - 1) {
      return const SizedBox.shrink();
    }

    final nextStation = world.stations[currentIndex + 1];
    final alreadyPassed = widget.attempt.percent >= widget.attempt.passPercent;
    final nextUnlocked =
        alreadyPassed || progress.isStationUnlocked(world, nextStation);
    if (!nextUnlocked) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: CandyActionButton(
        label: 'Continue to ${nextStation.title}',
        icon: Icons.arrow_forward,
        onPressed: () {
          Navigator.of(context).pushReplacementNamed(
            StationPreviewScreen.routeName,
            arguments: nextStation.id,
          );
        },
      ),
    );
  }
}
