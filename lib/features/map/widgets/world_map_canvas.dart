import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/map/world_map_models.dart';
import 'package:bioquest/features/map/widgets/neon_dashed_path_painter.dart';
import 'package:bioquest/features/map/widgets/quest_node_widget.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

class WorldMapCanvas extends StatefulWidget {
  const WorldMapCanvas({
    super.key,
    required this.world,
    required this.progress,
    required this.zones,
    required this.currentIndex,
    required this.topPadding,
    required this.enableIdleAnimations,
    required this.onNodeTap,
  });

  final World world;
  final ProgressState progress;
  final List<ZoneDefinition> zones;
  final int currentIndex;
  final double topPadding;
  final bool enableIdleAnimations;
  final void Function(Station station, ZoneDefinition zone) onNodeTap;

  @override
  State<WorldMapCanvas> createState() => _WorldMapCanvasState();
}

class _WorldMapCanvasState extends State<WorldMapCanvas>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _dashController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _dashController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    if (widget.enableIdleAnimations && !_isTestEnvironment()) {
      _dashController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant WorldMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enableIdleAnimations != oldWidget.enableIdleAnimations) {
      if (widget.enableIdleAnimations && !_isTestEnvironment()) {
        _dashController.repeat();
      } else {
        _dashController
          ..stop()
          ..value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _dashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final nodeSize = _nodeSize(width);
        final layout = _buildLayout(
          width: width,
          nodeSize: nodeSize,
          stationCount: widget.world.stations.length,
          zones: widget.zones,
        );
        final markers = _buildZoneMarkers(
          zones: widget.zones,
          layout: layout,
          nodeSize: nodeSize,
        );

        return SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.only(
            top: widget.topPadding,
            bottom: 80 + MediaQuery.paddingOf(context).bottom,
          ),
          child: SizedBox(
            height: layout.contentHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _dashController,
                      builder: (context, child) => child!,
                      child: CustomPaint(
                        painter: NeonDashedPathPainter(
                          points: layout.pathPoints,
                          animation: _dashController,
                          strokeWidth: math.max(8, nodeSize * 0.2),
                          dashLength: math.max(18, nodeSize * 0.35),
                          dashGap: math.max(12, nodeSize * 0.22),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final marker in markers)
                  Positioned(
                    top: marker.y,
                    left: width * 0.12,
                    right: width * 0.12,
                    child: _ZoneMarker(zone: marker.zone),
                  ),
                for (final placement in layout.placements)
                  Positioned(
                    left: placement.center.dx - nodeSize / 2,
                    top: placement.center.dy - nodeSize / 2,
                    child: QuestNodeWidget(
                      key: ValueKey('quest_node_${placement.station.id}'),
                      station: placement.station,
                      unlocked: placement.unlocked,
                      bestStars: placement.bestStars,
                      accentColor: placement.accentColor,
                      size: nodeSize,
                      highlighted: placement.index == widget.currentIndex,
                      enableIdleAnimations: widget.enableIdleAnimations,
                      onTap: () =>
                          widget.onNodeTap(placement.station, placement.zone),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _nodeSize(double width) {
    if (width < 360) return 56;
    if (width < 420) return 64;
    if (width < 600) return 72;
    return 82;
  }

  _WorldMapLayout _buildLayout({
    required double width,
    required double nodeSize,
    required int stationCount,
    required List<ZoneDefinition> zones,
  }) {
    final horizontalPadding = math.max(24.0, width * 0.08);
    final availableWidth = width - horizontalPadding * 2;
    const xPattern = [0.18, 0.78, 0.32, 0.72, 0.24, 0.82];
    final minX = horizontalPadding + nodeSize * 0.45;
    final maxX = width - horizontalPadding - nodeSize * 0.45;
    final baseSpacing = math.max(140.0, nodeSize * 1.8);
    final zoneGap = math.max(120.0, nodeSize * 1.35);
    final topPadding = nodeSize * 0.8;
    final placements = <_QuestNodePlacement>[];
    var y = topPadding;

    for (var i = 0; i < stationCount; i += 1) {
      if (i != 0 && _isZoneStart(zones, i)) {
        y += zoneGap;
      }
      final patternIndex = i % xPattern.length;
      final wobble = math.sin(i * 0.9) * (availableWidth * 0.05);
      var x = horizontalPadding + availableWidth * xPattern[patternIndex];
      x = (x + wobble).clamp(minX, maxX).toDouble();
      final zone = zoneForIndex(zones, i);
      final station = widget.world.stations[i];
      placements.add(
        _QuestNodePlacement(
          index: i,
          center: Offset(x, y),
          station: station,
          zone: zone,
          unlocked: widget.progress.isStationUnlocked(widget.world, station),
          bestStars:
              widget.progress
                  .progressFor(widget.world.worldId, station.id)
                  ?.bestStars ??
              0,
          accentColor: zone.color,
        ),
      );
      y += baseSpacing;
    }

    final contentHeight = y + nodeSize * 1.4;

    return _WorldMapLayout(
      contentHeight: contentHeight,
      placements: placements,
      pathPoints: placements
          .map((placement) => placement.center)
          .toList(growable: false),
    );
  }

  bool _isZoneStart(List<ZoneDefinition> zones, int index) {
    for (final zone in zones) {
      if (zone.startIndex == index) {
        return true;
      }
    }
    return false;
  }

  List<_ZoneMarkerPlacement> _buildZoneMarkers({
    required List<ZoneDefinition> zones,
    required _WorldMapLayout layout,
    required double nodeSize,
  }) {
    if (zones.isEmpty || layout.placements.isEmpty) {
      return const [];
    }

    final placements = <_ZoneMarkerPlacement>[];
    final minSpacing = nodeSize * 1.4;
    double lastY = -double.infinity;

    for (final zone in zones) {
      final startIndex = zone.startIndex.clamp(0, layout.placements.length - 1);
      final anchor = layout.placements[startIndex].center;
      var y = anchor.dy - nodeSize * 1.1;
      if (y < 12) {
        y = 12;
      }
      if ((y - lastY).abs() < minSpacing) {
        y = lastY + minSpacing;
      }
      placements.add(_ZoneMarkerPlacement(y: y, zone: zone));
      lastY = y;
    }

    return placements;
  }

  bool _isTestEnvironment() {
    var isTest = false;
    assert(() {
      isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
      return true;
    }());
    return isTest;
  }
}

class _WorldMapLayout {
  const _WorldMapLayout({
    required this.contentHeight,
    required this.placements,
    required this.pathPoints,
  });

  final double contentHeight;
  final List<_QuestNodePlacement> placements;
  final List<Offset> pathPoints;
}

class _QuestNodePlacement {
  const _QuestNodePlacement({
    required this.index,
    required this.center,
    required this.station,
    required this.zone,
    required this.unlocked,
    required this.bestStars,
    required this.accentColor,
  });

  final int index;
  final Offset center;
  final Station station;
  final ZoneDefinition zone;
  final bool unlocked;
  final int bestStars;
  final Color accentColor;
}

class _ZoneMarkerPlacement {
  const _ZoneMarkerPlacement({required this.y, required this.zone});

  final double y;
  final ZoneDefinition zone;
}

class _ZoneMarker extends StatelessWidget {
  const _ZoneMarker({required this.zone});

  final ZoneDefinition zone;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              zone.spriteAsset,
              width: 26,
              height: 26,
              fit: BoxFit.contain,
              color: zone.color.withValues(alpha: 0.95),
              colorBlendMode: BlendMode.screen,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.blur_on, color: zone.color, size: 22),
            ),
            const SizedBox(width: 8),
            Text(
              zone.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                shadows: [
                  Shadow(
                    color: zone.color.withValues(alpha: 0.6),
                    blurRadius: 12,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 3,
          width: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                zone.color.withValues(alpha: 0.9),
                Colors.transparent,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: zone.color.withValues(alpha: 0.55),
                blurRadius: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
