import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/widgets/station_node.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  static const routeName = '/map';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () =>
                Navigator.of(context).pushNamed(SettingsScreen.routeName),
          ),
        ],
      ),
      body: worldAsync.when(
        data: (world) => progressAsync.when(
          data: (progress) => _MapPath(world: world, progress: progress),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _MapError(ref: ref, error: error),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _MapError(ref: ref, error: error),
      ),
    );
  }
}

class _MapError extends StatelessWidget {
  const _MapError({required this.ref, required this.error});

  final WidgetRef ref;
  final Object error;

  String get _message {
    if (error is FormatException) {
      final message = (error as FormatException).message;
      if (message.isNotEmpty) {
        return message;
      }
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
            const Icon(Icons.error_outline, size: 52),
            const SizedBox(height: 16),
            Text(
              'Unable to load stations.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please check that the local content is valid and try again.',
              textAlign: TextAlign.center,
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(worldProvider);
                ref.invalidate(progressControllerProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPath extends StatelessWidget {
  const _MapPath({required this.world, required this.progress});

  final World world;
  final ProgressState progress;

  @override
  Widget build(BuildContext context) {
    const double spacing = 170;
    const double startTop = 32;
    final double height = max(
      400,
      startTop + (world.stations.length - 1) * spacing + 160,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  world.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  world.subtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned(
                  top: startTop - 8,
                  left: 48,
                  bottom: 24,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                for (var index = 0; index < world.stations.length; index++)
                  _buildStationNode(context, index, spacing, startTop),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationNode(
    BuildContext context,
    int index,
    double spacing,
    double startTop,
  ) {
    final station = world.stations[index];
    final unlocked = progress.isStationUnlocked(world, station);
    final double top = startTop + index * spacing;
    final message = _lockedMessage(world, station);

    void handleTap() {
      if (!unlocked) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        return;
      }
      Navigator.of(
        context,
      ).pushNamed(StationPreviewScreen.routeName, arguments: station.id);
    }

    return Positioned(
      top: top,
      left: 64,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: unlocked
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
            child: Icon(
              station.isBoss ? Icons.shield : Icons.circle,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          StationNode(station: station, unlocked: unlocked, onTap: handleTap),
        ],
      ),
    );
  }

  String _lockedMessage(World world, Station station) {
    final index = world.stations.indexWhere((entry) => entry.id == station.id);
    if (index <= 0) {
      return 'This station is locked for now.';
    }
    final previous = world.stations[index - 1];
    return 'Pass ${previous.title} (>= ${previous.passPercent.toStringAsFixed(0)}%) to unlock ${station.title}.';
  }
}
