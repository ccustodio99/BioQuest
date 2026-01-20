import 'dart:math' as math;

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart' as content;
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/map/flame/components/map_path_component.dart';
import 'package:bioquest/features/map/flame/components/station_info_component.dart';
import 'package:bioquest/features/map/flame/components/station_node_component.dart';
import 'package:bioquest/features/map/flame/components/world_gradient_overlay_component.dart';
import 'package:bioquest/features/map/map_path_helpers.dart';

typedef StationCallback = void Function(content.Station station);

class BioQuestMapGame extends FlameGame
    with DragCallbacks, ScaleCallbacks, TapCallbacks {
  BioQuestMapGame({
    required content.World world,
    required ProgressState progress,
    required this.onStationTap,
    required this.onStationLongPress,
    required this.onLockedTap,
    required this.reduceMotion,
    this.enableIdleAnimations = true,
  }) : _contentWorld = world,
       _progress = progress;

  final content.World _contentWorld;
  final ProgressState _progress;
  final StationCallback onStationTap;
  final StationCallback onStationLongPress;
  final StationCallback onLockedTap;
  final bool reduceMotion;
  final bool enableIdleAnimations;

  final Map<StationNodeState, Sprite> _sprites = {};
  final Images _assetImages = Images(prefix: 'assets/');
  final List<StationNodeComponent> _nodes = [];
  final List<StationInfoComponent> _infoButtons = [];
  MapPathComponent? _pathComponent;
  WorldGradientOverlayComponent? _overlayComponent;
  Vector2 _worldSize = Vector2.zero();
  final Vector2 _latestViewportSize = Vector2.zero();
  bool _assetsLoaded = false;
  bool _hasFocused = false;
  Effect? _focusEffect;

  static const double _topPadding = 150;
  static const double _bottomPadding = 240;
  static const double _nodeHorizontalSafe = 32;
  static const double _nodeSideMargin = 48;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadSprites();
    await _setupParallax();
    _assetsLoaded = true;
    _latestViewportSize.setFrom(size);
    _maybeBuildScene();
    if (_isTestEnvironment()) {
      pauseEngine();
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _latestViewportSize.setFrom(size);
    _maybeBuildScene();
  }

  void _maybeBuildScene() {
    if (!_assetsLoaded) {
      debugPrint(
        'BioQuestMapGame: assets not loaded yet; deferring scene build.',
      );
      return;
    }
    if (_latestViewportSize.x <= 0 || _latestViewportSize.y <= 0) {
      debugPrint(
        'BioQuestMapGame: viewport size $_latestViewportSize invalid; '
        'waiting for resize.',
      );
      return;
    }
    debugPrint(
      'BioQuestMapGame: triggering scene build for viewport $_latestViewportSize',
    );
    _buildScene(_latestViewportSize);
    if (!_hasFocused) {
      _focusOnCurrentStation(animate: !reduceMotion);
      _hasFocused = true;
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    camera.viewfinder.position -= event.canvasDelta / camera.viewfinder.zoom;
  }

  @override
  void onScaleUpdate(ScaleUpdateEvent event) {
    if (event.pointerCount < 2) {
      return;
    }
    final zoom = (camera.viewfinder.zoom * event.scale).clamp(0.7, 1.6);
    camera.viewfinder.zoom = zoom;
  }

  Future<void> _loadSprites() async {
    final paths = StationNodeAssets.paths.values.toSet().toList();
    await _assetImages.loadAll(paths);
    for (final entry in StationNodeAssets.paths.entries) {
      _sprites[entry.key] = Sprite(_assetImages.fromCache(entry.value));
    }
  }

  Future<void> _setupParallax() async {
    final baseVelocity = reduceMotion ? Vector2.zero() : Vector2(0, 6);
    final parallax = await loadParallaxComponent(
      [ParallaxImageData('backgrounds/background.png')],
      baseVelocity: baseVelocity,
      repeat: ImageRepeat.repeat,
      alignment: Alignment.topCenter,
      fill: LayerFill.height,
      images: _assetImages,
      priority: -10,
    );
    camera.viewport.add(parallax);
  }

  void _buildScene(Vector2 viewportSize) {
    debugPrint('BioQuestMapGame: building scene for viewport $viewportSize');
    final layout = _buildLayout(viewportSize);
    debugPrint(
      'BioQuestMapGame: layout width ${layout.width}, height ${layout.height}, '
      'placements ${layout.placements.length}',
    );
    _worldSize = Vector2(layout.width, layout.height);
    _ensureOverlay(_worldSize);
    _updateCameraBounds();

    final pathPoints = layout.placements
        .map((placement) => placement.position)
        .toList(growable: false);
    final pathComponent = _pathComponent;
    if (pathComponent == null) {
      _pathComponent = MapPathComponent(
        points: pathPoints,
        thickness: layout.pathThickness,
      )..priority = 0;
      world.add(_pathComponent!);
    }

    if (_nodes.isEmpty) {
      for (final placement in layout.placements) {
        final station = placement.station;
        final state = _resolveNodeState(station);
        final highlighted = placement.index == _currentStationIndex();
        final node = StationNodeComponent(
          station: station,
          state: state,
          size: Vector2.all(layout.nodeSize),
          sprites: _sprites,
          onTap: onStationTap,
          onLongPress: onStationLongPress,
          onLockedTap: onLockedTap,
          reduceMotion: reduceMotion || !enableIdleAnimations,
          highlighted: highlighted,
        )..position = placement.position;
        _nodes.add(node);
        world.add(node);
        debugPrint(
          'BioQuestMapGame: added node ${station.id} at ${placement.position} '
          'state $state highlighted $highlighted',
        );
      }
    } else {
      for (final placement in layout.placements) {
        final node = _nodes[placement.index];
        final station = placement.station;
        node.position = placement.position;
        node.updateVisuals(
          state: _resolveNodeState(station),
          size: Vector2.all(layout.nodeSize),
          highlighted: placement.index == _currentStationIndex(),
          sprites: _sprites,
        );
      }
    }

    _refreshInfoButtons(layout.nodeSize, layout.placements);

    _pathComponent?.updatePath(
      points: pathPoints,
      thickness: layout.pathThickness,
      size: _worldSize,
    );
    debugPrint(
      'BioQuestMapGame: path updated with ${pathPoints.length} points',
    );
  }

  void _updateCameraBounds() {
    camera.setBounds(
      Rectangle.fromLTWH(0, 0, _worldSize.x, _worldSize.y),
      considerViewport: true,
    );
  }

  void _focusOnCurrentStation({required bool animate}) {
    final index = _currentStationIndex();
    if (index < 0 || index >= _nodes.length) {
      return;
    }
    final target = _nodes[index].position.clone();
    _focusEffect?.removeFromParent();
    _focusEffect = null;
    if (!animate || reduceMotion) {
      camera.viewfinder.position = target;
      return;
    }
    final effect = MoveEffect.to(
      target,
      EffectController(duration: 0.6, curve: Curves.easeOutCubic),
    );
    _focusEffect = effect;
    camera.viewfinder.add(effect);
  }

  int _currentStationIndex() {
    for (var index = 0; index < _contentWorld.stations.length; index++) {
      final station = _contentWorld.stations[index];
      final unlocked = _progress.isStationUnlocked(_contentWorld, station);
      final bestStars =
          _progress.progressFor(_contentWorld.worldId, station.id)?.bestStars ??
          0;
      if (unlocked && bestStars == 0) {
        return index;
      }
    }
    return _contentWorld.stations.isEmpty
        ? -1
        : _contentWorld.stations.length - 1;
  }

  StationNodeState _resolveNodeState(content.Station station) {
    final unlocked = _isStationUnlocked(station);
    if (!unlocked) {
      return StationNodeState.locked;
    }
    final bestStars =
        _progress.progressFor(_contentWorld.worldId, station.id)?.bestStars ??
        0;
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

  void _ensureOverlay(Vector2 worldSize) {
    final overlay = _overlayComponent;
    if (overlay == null) {
      _overlayComponent = WorldGradientOverlayComponent(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.08),
            Colors.transparent,
            Colors.white.withValues(alpha: 0.04),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        priority: -20,
      )..size = worldSize;
      world.add(_overlayComponent!);
    } else {
      overlay.size = worldSize;
    }
  }

  void _refreshInfoButtons(
    double nodeSize,
    List<_StationPlacement> placements,
  ) {
    for (final button in _infoButtons) {
      button.removeFromParent();
    }
    _infoButtons.clear();
    final offset = Vector2(nodeSize * 0.6, -nodeSize * 0.45);
    for (final placement in placements) {
      if (!_isStationUnlocked(placement.station)) {
        continue;
      }
      final info = StationInfoComponent(
        station: placement.station,
        onInfoTap: () => onStationLongPress(placement.station),
        reduceMotion: reduceMotion || !enableIdleAnimations,
      );
      info.position = placement.position + offset;
      _infoButtons.add(info);
      world.add(info);
    }
  }

  bool _isStationUnlocked(content.Station station) {
    return _progress.isStationUnlocked(_contentWorld, station);
  }

  _MapLayout _buildLayout(Vector2 viewportSize) {
    final stationCount = _contentWorld.stations.length;
    final width = viewportSize.x;
    final height = viewportSize.y;
    final baseSpacing = _baseSpacing(height, stationCount);
    final contentHeight = _contentHeight(height, stationCount, baseSpacing);
    final nodeSize = _nodeSize(width);
    final pathThickness = _pathThickness(width);
    final placements = _buildNodePlacements(
      count: stationCount,
      width: width,
      spacing: baseSpacing,
      nodeSize: nodeSize,
    );
    final enriched = <_StationPlacement>[];
    for (var index = 0; index < placements.length; index++) {
      enriched.add(
        _StationPlacement(
          index: index,
          station: _contentWorld.stations[index],
          position: placements[index],
        ),
      );
    }
    return _MapLayout(
      width: width,
      height: contentHeight,
      nodeSize: nodeSize,
      pathThickness: pathThickness,
      placements: enriched,
    );
  }

  double _baseSpacing(double height, int stationCount) {
    if (stationCount <= 0) {
      return 0;
    }
    final baseSpacing = height / (stationCount + 1);
    return baseSpacing.clamp(125.0, 190.0);
  }

  double _contentHeight(double height, int stationCount, double spacing) {
    final pathHeight =
        _topPadding + math.max(0, stationCount - 1) * spacing + _bottomPadding;
    return math.max(height, pathHeight);
  }

  double _nodeSize(double width) {
    if (width < 360) {
      return 74;
    }
    if (width < 420) {
      return 80;
    }
    if (width < 600) {
      return 88;
    }
    return 94;
  }

  double _pathThickness(double width) {
    if (width < 360) {
      return 20;
    }
    if (width < 420) {
      return 22;
    }
    if (width < 600) {
      return 26;
    }
    return 30;
  }

  List<Vector2> _buildNodePlacements({
    required int count,
    required double width,
    required double spacing,
    required double nodeSize,
  }) {
    if (count <= 0) {
      return const [];
    }
    const minXFraction = 0.25;
    const maxXFraction = 0.75;
    const sideScale = 1.05;
    const amplitudeFraction = 0.185;
    const secondaryFraction = 0.055;
    const primaryCycleCount = 3.1;
    const secondaryCycleCount = 5.4;
    const rippleVerticalFactor = 0.65;
    const rippleProgressFactor = 0.6;
    const rippleStrength = 0.25;

    final centerX = width * 0.5;
    final amplitude = width * amplitudeFraction * 0.90;
    final secondary = width * secondaryFraction * 0.90;
    final minX = width * (minXFraction * sideScale);
    final maxX = width * (1.0 - (1.0 - maxXFraction) * sideScale);
    final nodeRadius = nodeSize / 2;
    final horizontalMargin = math.min(_nodeSideMargin, width * 0.25);
    final minXWithMargin = minX + horizontalMargin;
    final maxXWithMargin = maxX - horizontalMargin;
    final inset = nodeRadius + _nodeHorizontalSafe + horizontalMargin;
    final safeMinX = math.max(minXWithMargin + nodeRadius, inset);
    final safeMaxX = math.min(maxXWithMargin - nodeRadius, width - inset);
    final clampedMinX = math.min(safeMinX, safeMaxX);
    final clampedMaxX = math.max(safeMinX, safeMaxX);
    return List.generate(count, (index) {
      final verticalIndex = (count - 1) - index;
      final progress = count <= 1 ? 0.0 : index / math.max(1, count - 1);
      final primaryWave = math.sin(
        progress * math.pi * primaryCycleCount + math.pi / 5,
      );
      final secondaryWave = math.sin(
        progress * math.pi * secondaryCycleCount + math.pi / 8,
      );
      final rippleWave = math.sin(
        verticalIndex * rippleVerticalFactor +
            progress * math.pi * rippleProgressFactor,
      );
      final amplitudeScale = 0.6 + (1.0 - (progress - 0.5).abs()) * 0.75;
      var dx =
          centerX +
          primaryWave * amplitude * amplitudeScale +
          secondaryWave * secondary * (0.7 + progress * 0.35) +
          rippleWave * secondary * rippleStrength;
      final turnOffset = calculateHorizontalTurnOffset(
        width: width,
        progress: progress,
      );
      dx += turnOffset;
      dx = dx.clamp(minX, maxX).toDouble();
      dx = dx.clamp(clampedMinX, clampedMaxX).toDouble();
      final dy =
          _topPadding +
          verticalIndex * spacing +
          math.sin(index * 0.55) * spacing * 0.08;
      return Vector2(dx, dy);
    });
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

class _MapLayout {
  const _MapLayout({
    required this.width,
    required this.height,
    required this.nodeSize,
    required this.pathThickness,
    required this.placements,
  });

  final double width;
  final double height;
  final double nodeSize;
  final double pathThickness;
  final List<_StationPlacement> placements;
}

class _StationPlacement {
  const _StationPlacement({
    required this.index,
    required this.station,
    required this.position,
  });

  final int index;
  final content.Station station;
  final Vector2 position;
}

class StationNodeAssets {
  static const Map<StationNodeState, String> paths = {
    StationNodeState.unlocked: 'map_nodes/station_unlocked.png',
    StationNodeState.locked: 'map_nodes/station_locked.png',
    StationNodeState.completed1: 'map_nodes/station_completed_1.png',
    StationNodeState.completed2: 'map_nodes/station_completed_2.png',
    StationNodeState.completed3: 'map_nodes/station_completed_3.png',
  };
}
