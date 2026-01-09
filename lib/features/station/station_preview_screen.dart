import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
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
      appBar: AppBar(title: const Text('Station Preview')),
      body: worldAsync.when(
        data: (world) => progressAsync.when(
          data: (progress) => _StationPreviewContent(
            world: world,
            stationId: stationId,
            progress: progress,
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _StationPreviewError(error: error),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _StationPreviewError(error: error),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(station.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(
                label: Text('Pass ${station.passPercent.toStringAsFixed(0)}%'),
              ),
              if (station.isCheckpoint) const Chip(label: Text('Checkpoint')),
              if (station.isBoss) const Chip(label: Text('Boss')),
            ],
          ),
          const SizedBox(height: 24),
          MicroLessonCard(microLesson: station.microLesson),
          const SizedBox(height: 16),
          Text('${station.questionCount} questions'),
          const Spacer(),
          if (requirementMessage != null) ...[
            Text(
              requirementMessage,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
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
              child: const Text('Start Quiz'),
            ),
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
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            Text(
              'Unable to load station details.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(_message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
