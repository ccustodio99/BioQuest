import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/models.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  static const routeName = '/map';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: worldAsync.when(
        data: (world) => _StationList(world: world),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _MapError(ref: ref, error: error),
      ),
    );
  }
}

class _StationList extends StatelessWidget {
  const _StationList({required this.world});

  final World world;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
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
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: world.stations.length,
            itemBuilder: (context, index) {
              final station = world.stations[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    leading: Icon(
                      station.isBoss ? Icons.shield : Icons.location_on,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(station.title),
                    subtitle: Text(
                      '${station.questions.length} questions - ${station.passPercent.toStringAsFixed(0)}% pass',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (station.isCheckpoint)
                          Text(
                            'Checkpoint',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        if (station.isBoss)
                          Text(
                            'Boss',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                      ],
                    ),
                    onTap: () {},
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
            Text(_message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.refresh(worldProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
