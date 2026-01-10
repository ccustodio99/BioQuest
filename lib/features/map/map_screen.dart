import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/widgets/level_popup_sheet.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';
import 'package:bioquest/features/worlds/world_select_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/widgets/station_node_icon.dart';
import 'package:bioquest/features/map/widgets/map_path_painter.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  static const routeName = '/map';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.unlockedStationGradient,
            ),
            child: Image.asset(
              'assets/branding/bioquest_quizpath_icon.png',
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.biotech, color: Colors.white, size: 28),
            ),
          ),
        ),
        title: Text(
          'BioQuest Map',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
        actions: [
          IconButton(
            icon: _actionIcon(Icons.eco),
            tooltip: 'Select world',
            onPressed: () =>
                Navigator.of(context).pushNamed(WorldSelectScreen.routeName),
          ),
          IconButton(
            icon: _actionIcon(Icons.science),
            tooltip: 'Daily challenge',
            onPressed: () =>
                Navigator.of(context).pushNamed(DailyChallengeScreen.routeName),
          ),
          IconButton(
            icon: _actionIcon(Icons.bug_report),
            tooltip: 'Settings',
            onPressed: () =>
                Navigator.of(context).pushNamed(SettingsScreen.routeName),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          image: DecorationImage(
            image: const AssetImage('assets/backgrounds/background.jpg'),
            fit: BoxFit.cover,
            onError: (exception, stackTrace) {},
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.45),
                Colors.black.withOpacity(0.2),
                Colors.white.withOpacity(0.08),
              ],
            ),
          ),
          child: SafeArea(
            child: worldAsync.when(
              data: (world) => progressAsync.when(
                data: (progress) => _MapPath(world: world, progress: progress),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (error, _) => _MapError(ref: ref, error: error),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (error, _) => _MapError(ref: ref, error: error),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white24,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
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
            const Icon(Icons.error_outline, size: 52, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              'Unable to load stations.',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please check that the local content is valid and try again.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _message,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.white60),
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

  static const double _topPadding = 140;
  static const double _bottomPadding = 220;

  @override
  Widget build(BuildContext context) {
    if (world.stations.isEmpty) {
      return const _EmptyMapState();
    }

    final currentIndex = _currentStationIndex();

    return LayoutBuilder(
      builder: (context, constraints) {
        final stationCount = world.stations.length;
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final baseSpacing = _baseSpacing(height, stationCount);
        final contentHeight = _contentHeight(height, stationCount, baseSpacing);
        final placements = _buildNodePlacements(
          count: stationCount,
          width: width,
          spacing: baseSpacing,
        );
        final pathPoints = placements
            .map((placement) => placement.center)
            .toList(growable: false);
        final nodeSize = _nodeSize(width);

        return SingleChildScrollView(
          child: SizedBox(
            height: contentHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: MapPathPainter(
                      points: pathPoints,
                      gradient: AppTheme.candyPulseGradient,
                      thickness: _pathThickness(width),
                    ),
                  ),
                ),
                for (final placement in placements)
                  Positioned(
                    left: placement.center.dx - nodeSize / 2,
                    top: placement.center.dy - nodeSize / 2,
                    child: _StationNodeButton(
                      station: world.stations[placement.index],
                      world: world,
                      progress: progress,
                      highlighted: placement.index == currentIndex,
                      size: nodeSize,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _currentStationIndex() {
    for (var index = 0; index < world.stations.length; index++) {
      final station = world.stations[index];
      final unlocked = progress.isStationUnlocked(world, station);
      final bestStars =
          progress.progressFor(world.worldId, station.id)?.bestStars ?? 0;
      if (unlocked && bestStars == 0) {
        return index;
      }
    }
    return world.stations.isEmpty ? -1 : world.stations.length - 1;
  }

  double _baseSpacing(double height, int stationCount) {
    final baseSpacing = height / (stationCount + 1);
    return baseSpacing.clamp(110.0, 175.0);
  }

  double _contentHeight(double height, int stationCount, double spacing) {
    final pathHeight =
        _topPadding + math.max(0, stationCount - 1) * spacing + _bottomPadding;
    return math.max(height, pathHeight);
  }

  double _nodeSize(double width) {
    if (width < 360) {
      return 72;
    }
    if (width < 420) {
      return 76;
    }
    if (width < 600) {
      return 82;
    }
    return 88;
  }

  double _pathThickness(double width) {
    if (width < 360) {
      return 18;
    }
    if (width < 420) {
      return 20;
    }
    if (width < 600) {
      return 24;
    }
    return 28;
  }

  List<_NodePlacement> _buildNodePlacements({
    required int count,
    required double width,
    required double spacing,
  }) {
    final leftX = width * 0.25;
    final rightX = width * 0.72;
    final wobble = width * 0.03;
    return List.generate(count, (index) {
      final baseX = index.isEven ? leftX : rightX;
      final dx = baseX + math.sin(index * 1.15) * wobble;
      final dy = _topPadding + index * spacing;
      return _NodePlacement(index: index, center: Offset(dx, dy));
    });
  }
}

class _NodePlacement {
  const _NodePlacement({required this.index, required this.center});

  final int index;
  final Offset center;
}

class _StationNodeButton extends StatelessWidget {
  const _StationNodeButton({
    required this.station,
    required this.world,
    required this.progress,
    required this.highlighted,
    required this.size,
  });

  final Station station;
  final World world;
  final ProgressState progress;
  final bool highlighted;
  final double size;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isStationUnlocked(world, station);
    final progressRecord = progress.progressFor(world.worldId, station.id);
    final bestStars = progressRecord?.bestStars ?? 0;
    final bestPercent = progressRecord?.bestPercent ?? 0;
    final nodeState = _resolveNodeState(unlocked, bestStars);
    final message = _lockedMessage(world, station);

    void handleTap() {
      if (!unlocked) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        return;
      }
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (sheetContext) {
          return LevelPopupSheet(
            station: station,
            bestPercent: bestPercent,
            bestStars: bestStars,
            onStart: () {
              Navigator.of(sheetContext).pop();
              Navigator.of(context).pushNamed(
                StationPreviewScreen.routeName,
                arguments: station.id,
              );
            },
          );
        },
      );
    }

    return Semantics(
      button: true,
      label: station.title,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: handleTap,
          radius: size * 0.65,
          containedInkWell: true,
          highlightShape: BoxShape.circle,
          child: StationNodeIcon(
            state: nodeState,
            highlighted: highlighted,
            size: size,
            badge: _resolveNodeBadge(station),
          ),
        ),
      ),
    );
  }
}

class _EmptyMapState extends StatelessWidget {
  const _EmptyMapState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map_outlined, size: 48, color: Colors.white70),
            const SizedBox(height: 12),
            Text(
              'No stations available yet.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Check back soon for the next biology trail.',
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

StationNodeState _resolveNodeState(bool unlocked, int bestStars) {
  if (!unlocked) {
    return StationNodeState.locked;
  }
  if (bestStars <= 0) {
    return StationNodeState.unlocked;
  }
  if (bestStars == 1) {
    return StationNodeState.completed1;
  }
  if (bestStars == 2) {
    return StationNodeState.completed2;
  }
  return StationNodeState.completed3;
}

StationNodeBadge? _resolveNodeBadge(Station station) {
  if (station.isBoss) {
    return StationNodeBadge.boss;
  }
  if (station.isCheckpoint) {
    return StationNodeBadge.checkpoint;
  }
  return null;
}

String _lockedMessage(World world, Station station) {
  final index = world.stations.indexWhere((entry) => entry.id == station.id);
  if (index <= 0) {
    return 'This station is locked for now.';
  }
  final previous = world.stations[index - 1];
  return 'Pass ${previous.title} (>= ${previous.passPercent.toStringAsFixed(0)}%) to unlock ${station.title}.';
}
