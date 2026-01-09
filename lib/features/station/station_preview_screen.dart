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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStationHeader(context, station, unlocked),
          const SizedBox(height: 24),
          MicroLessonCard(microLesson: station.microLesson),
          const SizedBox(height: 20),
          Text(
            '${station.questionCount} questions',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          BioBadge(
            label: 'Pass target',
            icon: Icons.flag,
            value: '${station.passPercent.toStringAsFixed(0)}%',
            gradient: AppTheme.worldInfoGradient,
          ),
          const SizedBox(height: 14),
          if (requirementMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.redAccent.withOpacity(0.2),
                    Colors.redAccent.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent.withOpacity(0.6)),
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
              label: 'Start Quiz',
              icon: Icons.auto_awesome,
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
    final icon = station.isBoss ? Icons.local_fire_department : Icons.biotech;
    final lessonTitle = station.microLesson.title.trim();
    final description = lessonTitle.isEmpty || lessonTitle == 'Micro-lesson'
        ? 'Master the checkpoint questions'
        : lessonTitle;

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppTheme.worldInfoGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  station.title,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                label: station.isCheckpoint ? 'Checkpoint' : 'Station',
                icon: Icons.track_changes,
                gradient: AppTheme.worldInfoGradient,
              ),
              if (station.isBoss)
                const BioBadge(
                  label: 'Boss',
                  icon: Icons.local_fire_department,
                ),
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
