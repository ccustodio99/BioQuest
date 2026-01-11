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
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/star_row.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/candy_action_button.dart';
import 'package:bioquest/shared/widgets/parallax_background.dart';
import 'package:bioquest/shared/widgets/tilt_surface.dart';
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
        tileAsset: 'assets/backgrounds/bio_pattern_tile.png',
        tileOpacity: 0.12,
        child: ParallaxBackground(
          layers: ambientParallaxLayers(),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildScoreCard(context, station),
                  const SizedBox(height: 14),
                  if (station != null) ...[
                    MicroLessonCard(microLesson: station.microLesson),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    'Review',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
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
                        return TiltSurface(
                          child: BioCandyPanel(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _ReviewCardScrim(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        result.prompt,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(color: Colors.white),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Correct answer: ${result.correctAnswer}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        result.explanation,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: Colors.white60),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 10),
                  if (worldState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Unable to determine next station: ${worldState.error}.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.redAccent,
                        ),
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
                  const SizedBox(height: 6),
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
      ),
    );
  }

  Widget _buildScoreCard(BuildContext context, Station? station) {
    final theme = Theme.of(context);
    final passed = widget.attempt.percent >= widget.attempt.passPercent;
    final cardGradient = passed
        ? AppTheme.stationCardGradient
        : AppTheme.failureGradient;
    final badgeGradient = passed
        ? AppTheme.unlockedStationGradient
        : AppTheme.failureGradient;
    final badgeLabel = passed ? 'PASS' : 'FAIL';
    final badgeIcon = passed ? Icons.verified : Icons.close;
    final topicAsset = station?.stationSpriteAsset ?? station?.stationHeroAsset;

    return TiltSurface(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.94, end: 1.0),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: cardGradient,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(-2, -4),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.attempt.sessionTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text(
                        '${widget.attempt.percent.toStringAsFixed(1)}%',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _PassFailBadge(
                        label: badgeLabel,
                        icon: badgeIcon,
                        gradient: badgeGradient,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _StarCelebrationRow(
                    stars: widget.attempt.stars,
                    animate: true,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      BioBadge(
                        label: 'Result',
                        icon: passed ? Icons.emoji_events : Icons.refresh,
                        value: passed ? 'Success' : 'Retry',
                        gradient: passed
                            ? AppTheme.unlockedStationGradient
                            : AppTheme.lockedStationGradient,
                      ),
                      BioBadge(
                        label: '${widget.attempt.stars} Stars',
                        icon: Icons.star,
                        value: '${widget.attempt.stars}/3',
                        gradient: AppTheme.worldInfoGradient,
                        inverse: widget.attempt.stars == 0,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.attempt.correctAnswers} of ${widget.attempt.totalQuestions} correct',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              if (topicAsset != null)
                Positioned(
                  top: -12,
                  right: -10,
                  child: _ResultsTopicBadge(asset: topicAsset),
                ),
            ],
          ),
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

class _ReviewCardScrim extends StatelessWidget {
  const _ReviewCardScrim({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: child,
    );
  }
}

class _PassFailBadge extends StatelessWidget {
  const _PassFailBadge({
    required this.label,
    required this.icon,
    required this.gradient,
  });

  final String label;
  final IconData icon;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultsTopicBadge extends StatelessWidget {
  const _ResultsTopicBadge({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        gradient: AppTheme.worldInfoGradient,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.bubble_chart, color: Colors.white70),
        ),
      ),
    );
  }
}

class _StarCelebrationRow extends StatefulWidget {
  const _StarCelebrationRow({required this.stars, required this.animate});

  final int stars;
  final bool animate;

  @override
  State<_StarCelebrationRow> createState() => _StarCelebrationRowState();
}

class _StarCelebrationRowState extends State<_StarCelebrationRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _sparkleOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scale = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _sparkleOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    if (widget.animate && widget.stars > 0) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _StarCelebrationRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && widget.stars > 0 && oldWidget.stars != widget.stars) {
      _controller
        ..stop()
        ..value = 0.0
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            Transform.scale(
              scale: _scale.value,
              child: StarRow(
                count: widget.stars,
                size: 28,
                spacing: 8,
                animate: widget.animate,
              ),
            ),
            if (widget.stars > 0)
              Positioned(
                right: 6,
                top: -4,
                child: Opacity(
                  opacity: _sparkleOpacity.value * 0.7,
                  child: Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
