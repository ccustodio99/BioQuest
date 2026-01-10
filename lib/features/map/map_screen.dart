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
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';
import 'package:bioquest/features/worlds/world_select_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/candy_chip.dart';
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
      body: CandyBackground(
        tileAsset: 'assets/backgrounds/bio_pattern_tile.png',
        tileOpacity: 0.22,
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

  static const double _startTop = 80;
  static const double _bottomPadding = 260;

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentStationIndex();
    final spacing = _responsiveSpacing(
      MediaQuery.of(context).size.height,
      world.stations.length,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: _buildWorldHeader(context),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final placements = _buildNodePlacements(
                  count: world.stations.length,
                  width: width,
                  startTop: _startTop,
                  spacing: spacing,
                );
                final stackHeight = max(
                  420,
                  _startTop +
                      max(0, world.stations.length - 1) * spacing +
                      _bottomPadding,
                ).toDouble();
                final pathPoints = _buildPathPoints(placements, spacing);

                return SizedBox(
                  height: stackHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: MapPathPainter(
                            points: pathPoints,
                            gradient: AppTheme.candyPulseGradient,
                            thickness: 28,
                          ),
                        ),
                      ),
                      for (final placement in placements)
                        ..._buildStationLayers(
                          context,
                          placement,
                          width,
                          highlighted: placement.index == currentIndex,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorldHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final boosters = progress.boosters;
    final completedStations = world.stations.where((station) {
      final best =
          progress.progressFor(world.worldId, station.id)?.bestPercent ?? 0;
      return best >= station.passPercent;
    }).length;

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.unlockedStationGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            world.title,
            style: textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            world.subtitle,
            style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _InfoPill(
                icon: Icons.map,
                label: 'Stations',
                value: '$completedStations/${world.stations.length}',
              ),
              _InfoPill(
                icon: Icons.lightbulb,
                label: 'Hints',
                value: '${boosters.hints}',
              ),
              _InfoPill(
                icon: Icons.filter_2,
                label: '50/50',
                value: '${boosters.fiftyFifty}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Iterable<Widget> _buildStationLayers(
    BuildContext context,
    _NodePlacement placement,
    double width, {
    required bool highlighted,
  }) sync* {
    final station = world.stations[placement.index];
    final unlocked = progress.isStationUnlocked(world, station);
    final progressRecord = progress.progressFor(world.worldId, station.id);
    final bestStars = progressRecord?.bestStars ?? 0;
    final bestPercent = progressRecord?.bestPercent ?? 0;
    final nodeState = _resolveNodeState(unlocked, bestStars);
    final message = _lockedMessage(world, station);

    final double iconSize = width < 420
        ? 52
        : width < 600
        ? 60
        : 68;
    final double iconTop = placement.center.dy - iconSize / 2;
    final double iconLeft = placement.center.dx - iconSize / 2;
    final double cardTop = placement.center.dy + iconSize / 2 + 12;
    final double cardWidth = min(320, width * 0.6);
    const double cardSpacing = 12;
    double cardLeft;
    if (placement.alignLeft) {
      cardLeft = iconLeft + iconSize + cardSpacing;
      cardLeft = min(cardLeft, width - cardWidth - 16);
    } else {
      cardLeft = iconLeft - cardWidth - cardSpacing;
      cardLeft = max(cardLeft, 16);
    }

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

    yield Positioned(
      top: iconTop,
      left: iconLeft,
      child: StationNodeIcon(
        state: nodeState,
        highlighted: highlighted,
        size: iconSize,
      ),
    );
    yield Positioned(
      top: cardTop,
      left: cardLeft,
      child: StationNode(
        station: station,
        unlocked: unlocked,
        onTap: handleTap,
        bestPercent: bestPercent,
        highlighted: highlighted,
        cardWidth: cardWidth,
      ),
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

  String _lockedMessage(World world, Station station) {
    final index = world.stations.indexWhere((entry) => entry.id == station.id);
    if (index <= 0) {
      return 'This station is locked for now.';
    }
    final previous = world.stations[index - 1];
    return 'Pass ${previous.title} (>= ${previous.passPercent.toStringAsFixed(0)}%) to unlock ${station.title}.';
  }

  double _responsiveSpacing(double screenHeight, int stationCount) {
    final baseSpacing = screenHeight / (max(1, stationCount) + 1);
    return baseSpacing.clamp(110.0, 240.0);
  }

  List<_NodePlacement> _buildNodePlacements({
    required int count,
    required double width,
    required double startTop,
    required double spacing,
  }) {
    final leftX = width * 0.22;
    final rightX = width * 0.75;
    return List.generate(count, (index) {
      final isLeft = index.isEven;
      final dx = isLeft ? leftX : rightX;
      final dy = startTop + index * spacing;
      return _NodePlacement(
        index: index,
        center: Offset(dx, dy),
        alignLeft: isLeft,
      );
    });
  }

  List<Offset> _buildPathPoints(
    List<_NodePlacement> placements,
    double spacing,
  ) {
    if (placements.isEmpty) {
      return const [];
    }
    final first = placements.first.center;
    final last = placements.last.center;
    return [
      Offset(first.dx, max(0.0, first.dy - spacing * 0.6)),
      ...placements.map((placement) => placement.center),
      Offset(last.dx, last.dy + spacing * 0.6),
    ];
  }
}

class _NodePlacement {
  const _NodePlacement({
    required this.index,
    required this.center,
    required this.alignLeft,
  });

  final int index;
  final Offset center;
  final bool alignLeft;
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({this.icon, required this.label, required this.value});

  final IconData? icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return CandyChip(
      icon: icon,
      label: label,
      value: value,
      gradient: AppTheme.worldInfoGradient,
    );
  }
}
