import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/candy_button.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/parallax_background.dart';
import 'package:bioquest/shared/widgets/tilt_surface.dart';
import 'package:bioquest/widgets/micro_lesson_card.dart';

class StationPreviewScreen extends ConsumerWidget {
  const StationPreviewScreen({super.key, required this.stationId});

  static const routeName = '/station_preview';

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Station Preview')),
      body: CandyBackground(
        child: ParallaxBackground(
          layers: ambientParallaxLayers(),
          child: SafeArea(
            child: worldAsync.when(
              data: (world) => progressAsync.when(
                data: (progress) => _StationPreviewContent(
                  world: world,
                  stationId: stationId,
                  progress: progress,
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (error, _) => _StationPreviewError(error: error),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (error, _) => _StationPreviewError(error: error),
            ),
          ),
        ),
      ),
    );
  }
}

class _StationPreviewContent extends StatelessWidget {
  const _StationPreviewContent({
    required this.world,
    required this.stationId,
    required this.progress,
  });

  final World world;
  final String stationId;
  final ProgressState progress;

  @override
  Widget build(BuildContext context) {
    final stationIndex = world.stations.indexWhere(
      (entry) => entry.id == stationId,
    );

    if (stationIndex == -1) {
      return Center(child: Text('Station "$stationId" could not be found.'));
    }

    final station = world.stations[stationIndex];
    final unlocked = progress.isStationUnlocked(world, station);
    String? requirementMessage;
    if (!unlocked) {
      if (stationIndex > 0) {
        final previousStation = world.stations[stationIndex - 1];
        requirementMessage =
            'Pass ${previousStation.title} (>= ${previousStation.passPercent.toStringAsFixed(0)}%) to unlock this station.';
      } else {
        requirementMessage = 'This station is locked for now.';
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStationHeader(context, station, unlocked),
          const SizedBox(height: 20),
          MicroLessonCard(microLesson: station.microLesson),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StationStatCard(
                  label: 'Questions',
                  value: '${station.questionCount}',
                  icon: Icons.bubble_chart,
                  gradient: AppTheme.worldInfoGradient,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StationStatCard(
                  label: 'Pass',
                  value: '${station.passPercent.toStringAsFixed(0)}%',
                  icon: Icons.biotech,
                  gradient: AppTheme.unlockedStationGradient,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (requirementMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.redAccent.withValues(alpha: 0.24),
                    Colors.redAccent.withValues(alpha: 0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.redAccent.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.redAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      requirementMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            child: CandyButton(
              label: 'Start',
              icon: Icons.play_arrow,
              onPressed: unlocked
                  ? () {
                      final session = QuizSession.fromStation(
                        world,
                        station,
                        seed: DateTime.now().millisecondsSinceEpoch,
                      );
                      Navigator.of(
                        context,
                      ).pushNamed(QuizScreen.routeName, arguments: session);
                    }
                  : null,
              gradient: AppTheme.candyPulseGradient,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationHeader(
    BuildContext context,
    Station station,
    bool unlocked,
  ) {
    final gradient = unlocked
        ? AppTheme.stationCardGradient
        : AppTheme.lockedStationGradient;
    final lessonTitle = station.microLesson.title.trim();
    final description = lessonTitle.isEmpty || lessonTitle == 'Micro-lesson'
        ? 'Master the checkpoint questions'
        : lessonTitle;
    final heroGraphic = _buildStationGraphic(station);

    return TiltSurface(
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(-2, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned(
                top: -28,
                right: -36,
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
                bottom: -40,
                left: -20,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        heroGraphic,
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            station.title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        BioBadge(
                          label: station.isCheckpoint
                              ? 'Checkpoint'
                              : 'Station',
                          icon: Icons.bubble_chart,
                          gradient: AppTheme.worldInfoGradient,
                        ),
                        if (station.isBoss)
                          const BioBadge(label: 'Boss', icon: Icons.bug_report),
                        BioBadge(
                          label: unlocked ? 'Unlocked' : 'Locked',
                          icon: unlocked ? Icons.lock_open : Icons.lock,
                          gradient: unlocked
                              ? AppTheme.candyPulseGradient
                              : AppTheme.lockedStationGradient,
                          inverse: !unlocked,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationGraphic(Station station) {
    final asset = station.stationHeroAsset ?? station.stationSpriteAsset;
    const double size = 70;
    if (asset != null) {
      return TiltSurface(
        maxTilt: 0.04,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: AppTheme.worldInfoGradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withOpacity(0.7),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.white24,
                child: const Icon(Icons.bubble_chart, color: Colors.white70),
              ),
            ),
          ),
        ),
      );
    }

    final icon = station.isBoss ? Icons.bug_report : Icons.biotech;
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: AppTheme.worldInfoGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}

class _StationStatCard extends StatelessWidget {
  const _StationStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  final String label;
  final String value;
  final IconData icon;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StationPreviewError extends StatelessWidget {
  const _StationPreviewError({required this.error});

  final Object error;

  String get _message {
    if (error is FormatException) {
      return (error as FormatException).message;
    }
    return error.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              'Unable to load station details.',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
