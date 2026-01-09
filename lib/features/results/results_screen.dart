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
      appBar: AppBar(title: const Text('Results')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.attempt.sessionTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.attempt.percent.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 4),
            Text(
              widget.attempt.percent >= widget.attempt.passPercent
                  ? 'Pass'
                  : 'Fail',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: widget.attempt.percent >= widget.attempt.passPercent
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 12),
            _buildStars(context, widget.attempt.stars),
            const SizedBox(height: 4),
            Text(
              '${widget.attempt.correctAnswers} of ${widget.attempt.totalQuestions} correct',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (station != null) ...[
              MicroLessonCard(microLesson: station.microLesson),
              const SizedBox(height: 16),
            ],
            const Text('Review'),
            const SizedBox(height: 8),
            Expanded(
              child: wrongQuestions.isEmpty
                  ? Center(
                      child: Text(
                        'Great job! No incorrect answers.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : ListView.builder(
                      itemCount: wrongQuestions.length,
                      itemBuilder: (context, index) {
                        final result = wrongQuestions[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  result.prompt,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Correct answer: ${result.correctAnswer}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  result.explanation,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            if (worldState.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Unable to determine next station: ${worldState.error}.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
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
                                    seed: DateTime.now().millisecondsSinceEpoch,
                                  );
                                  Navigator.of(context).pushReplacementNamed(
                                    QuizScreen.routeName,
                                    arguments: session,
                                  );
                                }
                              : null),
                    child: const Text('Retry'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        MapScreen.routeName,
                        (route) => false,
                      );
                    },
                    child: const Text('Back to Map'),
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
    );
  }

  Widget _buildStars(BuildContext context, int count) {
    return Row(
      children: List.generate(
        3,
        (index) => Icon(
          index < count ? Icons.star : Icons.star_border,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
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
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).pushReplacementNamed(
            StationPreviewScreen.routeName,
            arguments: nextStation.id,
          );
        },
        child: Text('Continue to ${nextStation.title}'),
      ),
    );
  }
}
