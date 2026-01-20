import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/widgets/locked_tooltip_bubble.dart';
import 'package:bioquest/features/map/map_depth_model.dart';
import 'package:bioquest/features/map/map_path_helpers.dart';
import 'package:bioquest/features/map/episode_layout.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';
import 'package:bioquest/features/worlds/world_select_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';
import 'package:bioquest/shared/widgets/parallax_background.dart';
import 'package:bioquest/widgets/station_node_icon.dart';
import 'package:bioquest/features/map/widgets/map_decoration_assets.dart';
import 'package:bioquest/features/map/widgets/map_decorations_layer.dart';
import 'package:bioquest/features/map/widgets/map_path_painter.dart';
import 'package:bioquest/features/map/widgets/node_shadow_painter.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key, this.enableIdleAnimations = true});

  static const routeName = '/map';
  final bool enableIdleAnimations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppTheme.appBarGradient),
          child: const SizedBox.expand(),
        ),
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: _brandIcon(context),
        ),
        title: const SizedBox.shrink(),
        actions: [
          CandyIconButton(
            icon: Icons.public,
            tooltip: 'Select world',
            gradient: AppTheme.unlockedStationGradient,
            onPressed: () =>
                Navigator.of(context).pushNamed(WorldSelectScreen.routeName),
          ),
          const SizedBox(width: 8),
          CandyIconButton(
            icon: Icons.local_fire_department,
            tooltip: 'Daily challenge',
            gradient: AppTheme.worldInfoGradient,
            showBadge: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(DailyChallengeScreen.routeName),
          ),
          const SizedBox(width: 8),
          CandyIconButton(
            icon: Icons.settings,
            tooltip: 'Settings',
            gradient: AppTheme.stationCardGradient,
            onPressed: () =>
                Navigator.of(context).pushNamed(SettingsScreen.routeName),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CandyBackground(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A0F2E),
            Color(0xFF2D1B4E),
            Color(0xFF1E3A5F),
            Color(0xFF1F1133),
            Color(0xFF0F0A1F),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        backgroundOpacity: 0.25,
        scrimOpacity: 0.24,
        vignetteOpacity: 0.18,
        child: SafeArea(
          child: worldAsync.when(
            data: (world) => progressAsync.when(
              data: (progress) => _MapPath(
                world: world,
                progress: progress,
                enableIdleAnimations: enableIdleAnimations,
              ),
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

  Widget _brandIcon(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    const size = 52.0;
    final highlight = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: 0.55),
        Colors.white.withValues(alpha: 0.0),
      ],
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppTheme.unlockedStationGradient,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
          width: 2,
        ),
        boxShadow: [
          ...tokens.buttonShadows,
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: size * 0.12,
              left: size * 0.12,
              child: Container(
                width: size * 0.45,
                height: size * 0.45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: highlight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                'assets/branding/bioquest_quizpath_icon.png',
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.biotech, color: Colors.white, size: 28),
              ),
            ),
          ],
        ),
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
                ).textTheme.bodyMedium?.copyWith(color: Colors.white60),
              ),
            ],
            const SizedBox(height: 16),
            CandyPillButton(
              onPressed: () {
                ref.invalidate(worldProvider);
                ref.invalidate(progressControllerProvider);
              },
              label: 'Retry',
            ),
          ],
        ),
      ),
    );
  }
}

const MapCameraConfig _defaultMapCameraConfig = MapCameraConfig(
  pitch: 0.04,
  yaw: 0.0,
  perspectiveDepth: 0.001,
);
const MapLightingConfig _defaultMapLightingConfig = MapLightingConfig();

/// Simple configuration for the map camera transform so the tilt can be tuned.
class MapCameraConfig {
  final double pitch;
  final double yaw;
  final double perspectiveDepth;

  const MapCameraConfig({
    this.pitch = 0.12,
    this.yaw = 0.02,
    this.perspectiveDepth = 0.0012,
  });

  Matrix4 buildTransform() {
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, perspectiveDepth)
      ..rotateX(pitch)
      ..rotateY(yaw);
    return matrix;
  }
}

/// Configures the lighting direction that drives highlights/shadows along the
/// candy path. Keep `baseDirection` normalized-ish (magnitude ~0.4–0.8) so the
/// resulting offsets stay subtle. `yawInfluence` lets the small camera yaw tilt
/// the light slightly without rescheduling the painter.
class MapLightingConfig {
  const MapLightingConfig({
    this.baseDirection = const Offset(-0.3, -0.6),
    this.yawInfluence = 0.28,
  });

  final Offset baseDirection;
  final double yawInfluence;

  Offset resolve({required double yaw}) {
    final candidate = baseDirection + Offset(yaw * yawInfluence, 0);
    final length = candidate.distance;
    if (length <= 0.001) {
      return const Offset(0, -1);
    }
    return candidate / length;
  }
}

class _MapPath extends StatefulWidget {
  const _MapPath({
    required this.world,
    required this.progress,
    required this.enableIdleAnimations,
  });

  final World world;
  final ProgressState progress;
  final bool enableIdleAnimations;

  @override
  State<_MapPath> createState() => _MapPathState();
}

class _MapPathState extends State<_MapPath>
    with SingleTickerProviderStateMixin {
  static const double _minTopPadding = 210;
  static const double _minBottomPadding = 65;
  static const double _mapScrollBottomPadding = 60;
  static const double _nodeHorizontalSafe = 32;
  static const double _nodeSideMargin = 48;
  static const double _mapPlaneOverscanFactor = 1.45;
  static const double _mapPlaneEdgeFadeStrength = 0.56;
  static const List<double> _mapPlaneHorizontalFadeStops = [
    0.0,
    0.10,
    0.50,
    0.90,
    1.0,
  ];
  static const List<double> _mapPlaneVerticalFadeStops = [0.0, 0.08, 1.0];
  static const double _foregroundParallaxFactor = 0.065;
  static const double _backgroundOverscanFactor = 1.35;
  static const double _seamBlendCenterFraction = 0.64;
  static const double _seamBlendHeight = 180;
  static const double _seamBlendOpacity = 0.22;
  static const int _episodeChunkSize = 12;
  static const double _episodeGapFactor = 0.24;
  static const double _episodeGapMin = 220;
  static const double _episodeGapMax = 320;
  static const double _separatorHeightFactor = 0.18;
  static const double _separatorMinHeight = 140;
  static const double _separatorMaxHeight = 220;
  static const double _initialScrollFocusFactor = 0.42;

  late final ScrollController _scrollController;
  late final AnimationController _pathGlowController;
  late final ValueNotifier<double> _scrollOffsetNotifier;
  late final VoidCallback _scrollListener;
  bool _initialScrollPerformed = false;
  bool _initialScrollScheduled = false;
  double? _pendingInitialScrollTarget;
  _MapLayoutCache? _layoutCache;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollOffsetNotifier = ValueNotifier<double>(0.0);
    _scrollListener = () {
      _scrollOffsetNotifier.value = _scrollController.offset;
    };
    _scrollController.addListener(_scrollListener);
    _pathGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    if (widget.enableIdleAnimations && !_isTestEnvironment()) {
      _pathGlowController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _MapPath oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.world.worldId != widget.world.worldId) {
      _initialScrollPerformed = false;
      _initialScrollScheduled = false;
      _pendingInitialScrollTarget = null;
      _layoutCache = null;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollOffsetNotifier.dispose();
    _scrollController.dispose();
    _pathGlowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layers = _mapParallaxLayers(context);
    final cameraTransform = _defaultMapCameraConfig.buildTransform();
    if (widget.world.stations.isEmpty) {
      return Transform(
        alignment: Alignment.topCenter,
        transform: cameraTransform,
        transformHitTests: true,
        child: ParallaxBackground(
          layers: layers,
          scrollOffset: _scrollOffsetNotifier,
          enableIdleMotion: false,
          child: const _EmptyMapState(),
        ),
      );
    }

    final currentIndex = _currentStationIndex();

    return Transform(
      alignment: Alignment.topCenter,
      transform: cameraTransform,
      transformHitTests: true,
      child: ParallaxBackground(
        layers: layers,
        scrollOffset: _scrollOffsetNotifier,
        enableIdleMotion: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final layout = _resolveLayout(
              width: width,
              height: height,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            );
            final depthModel = MapDepthModel(
              contentHeight: layout.totalContentHeight,
              taperConfig: const MapDepthTaperConfig(
                minNodeScale: 0.86,
                maxNodeScale: 1.06,
                minPathWidth: 10.0,
                maxPathWidth: 16.0,
              ),
            );
            final lightDirection = _defaultMapLightingConfig.resolve(
              yaw: _defaultMapCameraConfig.yaw,
            );
            final pathBaseGradient = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6BD9FF), Color(0xFF9F82FF), Color(0xFFF49AD9)],
            );
            final pathProgressGradient = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFD77A), Color(0xFFFF8BD3), Color(0xFF7CF3D8)],
            );
            final pathProgress = _calculatePathProgressForRange(
              startIndex: 0,
              stationCount: widget.world.stations.length,
            );
            final progressSummary = _MapProgressSummary.from(
              world: widget.world,
              progress: widget.progress,
            );
            final zoneDefinitions = _resolveZoneDefinitions(
              world: widget.world,
              boundaries: layout.boundaries,
            );
            final zoneInfo = _zoneDefinitionForIndex(
              zoneDefinitions,
              currentIndex,
            );
            final zoneMarkers = _buildZoneMarkers(
              zones: zoneDefinitions,
              layout: layout,
            );
            final nodeShadows = layout.uiPlacements
                .map(
                  (placement) => NodeShadowEntry(
                    center: placement.center,
                    depthT: depthModel.normalizedDepth(placement.center.dy),
                    nodeSize: layout.nodeSize,
                  ),
                )
                .toList(growable: false);

            final mapContent = SizedBox(
              height: layout.totalContentHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: MapDepthPainter(
                        points: layout.pathPoints,
                        thickness: _pathThickness(width),
                        lightDirection: lightDirection,
                        styleConfig: depthModel.styleConfig,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: MapDecorationsLayer(
                      decorations: layout.decorations,
                      animation: _pathGlowController,
                      enableIdleAnimations: widget.enableIdleAnimations,
                      renderBehindPath: true,
                      depthModel: depthModel,
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: MapPathPainter(
                        points: layout.pathPoints,
                        gradient: pathBaseGradient,
                        progressGradient: pathProgressGradient,
                        lightDirection: lightDirection,
                        depthModel: depthModel,
                        atmosphereConfig:
                            depthModel.styleConfig.atmosphereConfig,
                        progress: pathProgress,
                        animation: _pathGlowController,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: NodeShadowPainter(
                          shadows: nodeShadows,
                          lightDirection: lightDirection,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: MapDecorationsLayer(
                      decorations: layout.decorations,
                      animation: _pathGlowController,
                      enableIdleAnimations: widget.enableIdleAnimations,
                      renderBehindPath: false,
                      depthModel: depthModel,
                    ),
                  ),
                  for (final separator in layout.separators)
                    Positioned(
                      top: separator.yOffset,
                      left: 0,
                      width: width,
                      height: separator.height,
                      child: _EpisodeSeparator(
                        key: ValueKey(
                          'episode_separator_${separator.fromEpisodeIndex}',
                        ),
                        width: width,
                        height: separator.height,
                        lightDirection: lightDirection,
                        nodeSize: layout.nodeSize,
                      ),
                    ),
                  for (final marker in zoneMarkers)
                    Positioned(
                      top: marker.y,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: _MapZoneMarker(
                          label: marker.label,
                          accent: marker.color,
                          asset: marker.spriteAsset,
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.06),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.8],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        _LockedTooltipController.dismiss();
                      },
                    ),
                  ),
                  for (final placement in layout.uiPlacements)
                    Positioned(
                      left: placement.center.dx - layout.nodeSize / 2,
                      top: placement.center.dy - layout.nodeSize / 2,
                      child: _StationNodeButton(
                        station: widget.world.stations[placement.globalIndex],
                        world: widget.world,
                        progress: widget.progress,
                        highlighted: placement.globalIndex == currentIndex,
                        accentColor: _zoneDefinitionForIndex(
                          zoneDefinitions,
                          placement.globalIndex,
                        ).color,
                        size: layout.nodeSize,
                        scrollController: _scrollController,
                        enableIdleAnimations: widget.enableIdleAnimations,
                        depthStyle: depthModel.styleInfoForY(
                          placement.center.dy,
                        ),
                        lightDirection: lightDirection,
                      ),
                    ),
                ],
              ),
            );

            final safeAreaInsets = MediaQuery.paddingOf(context);
            final mapScrollPadding = EdgeInsets.only(
              top: 8,
              bottom: _mapScrollBottomPadding + safeAreaInsets.bottom,
            );

            _ensureInitialScroll(
              placements: layout.uiPlacements,
              currentIndex: currentIndex,
              viewportHeight: height,
              scrollPadding: mapScrollPadding,
            );

            final mapScroll = SingleChildScrollView(
              controller: _scrollController,
              padding: mapScrollPadding,
              child: _buildMapPlane(
                width: width,
                contentHeight: layout.totalContentHeight,
                child: mapContent,
              ),
            );

            return Stack(
              clipBehavior: Clip.none,
              children: [
                mapScroll,
                Positioned.fill(
                  child: _ForegroundBubbleOverlay(
                    scrollOffsetNotifier: _scrollOffsetNotifier,
                    parallaxFactor: _foregroundParallaxFactor,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _MapHud(
                    world: widget.world,
                    summary: progressSummary,
                    zone: zoneInfo,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMapPlane({
    required double width,
    required double contentHeight,
    required Widget child,
  }) {
    assert(
      _mapPlaneHorizontalFadeStops.length == 5,
      'Map plane horizontal fade stops must match the shader colors',
    );
    assert(
      _mapPlaneVerticalFadeStops.length == 3,
      'Map plane vertical fade stops must match the shader colors',
    );
    final overscanWidth = width * _mapPlaneOverscanFactor;
    final overscanHeight = contentHeight * _mapPlaneOverscanFactor;
    final fadeStrength = _mapPlaneEdgeFadeStrength.clamp(0.0, 1.0).toDouble();

    return SizedBox(
      width: width,
      height: contentHeight,
      child: ClipRect(
        child: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.white.withOpacity(0.0),
              Colors.white.withOpacity(fadeStrength),
              Colors.white,
              Colors.white.withOpacity(fadeStrength),
              Colors.white.withOpacity(0.0),
            ],
            stops: _mapPlaneHorizontalFadeStops,
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.0),
                Colors.white,
                Colors.white,
              ],
              stops: _mapPlaneVerticalFadeStops,
            ).createShader(bounds),
            blendMode: BlendMode.dstIn,
            child: OverflowBox(
              minWidth: width,
              maxWidth: overscanWidth,
              minHeight: contentHeight,
              maxHeight: overscanHeight,
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  int _currentStationIndex() {
    for (var index = 0; index < widget.world.stations.length; index++) {
      final station = widget.world.stations[index];
      final unlocked = widget.progress.isStationUnlocked(widget.world, station);
      final bestStars =
          widget.progress
              .progressFor(widget.world.worldId, station.id)
              ?.bestStars ??
          0;
      if (unlocked && bestStars == 0) {
        return index;
      }
    }
    return widget.world.stations.isEmpty
        ? -1
        : widget.world.stations.length - 1;
  }

  double _calculatePathProgressForRange({
    required int startIndex,
    required int stationCount,
  }) {
    final stations = widget.world.stations;
    if (stations.isEmpty || stationCount <= 0) {
      return 0.0;
    }

    final start = startIndex.clamp(0, stations.length - 1);
    final end = (start + stationCount).clamp(start, stations.length);
    var completed = 0;
    double partial = 0.0;

    for (var i = start; i < end; i += 1) {
      final station = stations[i];
      final bestPercent =
          widget.progress
              .progressFor(widget.world.worldId, station.id)
              ?.bestPercent ??
          0.0;
      if (bestPercent >= station.passPercent) {
        completed++;
        continue;
      }
      final threshold = station.passPercent > 0 ? station.passPercent : 1.0;
      partial = (bestPercent / threshold).clamp(0.0, 1.0);
      break;
    }

    final total = (end - start).clamp(1, stations.length);
    return ((completed + partial) / total).clamp(0.0, 1.0);
  }

  List<_ZoneDefinition> _resolveZoneDefinitions({
    required World world,
    required List<EpisodeBoundary> boundaries,
  }) {
    if (world.worldId == 'world_1' && world.stations.length >= 29) {
      return _bioQuestZoneDefinitions;
    }

    if (boundaries.isNotEmpty) {
      return boundaries
          .map((boundary) {
            final episodeIndex = boundary.episodeIndex;
            final sprite =
                _fallbackZoneSprites[episodeIndex %
                    _fallbackZoneSprites.length];
            final color =
                _fallbackZoneColors[episodeIndex % _fallbackZoneColors.length];
            return _ZoneDefinition(
              label: 'Zone ${episodeIndex + 1}',
              startIndex: boundary.startGlobalIndex,
              endIndex: boundary.endGlobalIndex,
              color: color,
              spriteAsset: sprite,
            );
          })
          .toList(growable: false);
    }

    return [
      _ZoneDefinition(
        label: 'Zone 1',
        startIndex: 0,
        endIndex: math.max(0, world.stations.length - 1),
        color: _fallbackZoneColors.first,
        spriteAsset: _fallbackZoneSprites.first,
      ),
    ];
  }

  _ZoneDefinition _zoneDefinitionForIndex(
    List<_ZoneDefinition> zones,
    int index,
  ) {
    final resolvedIndex = index < 0 ? 0 : index;
    for (final zone in zones) {
      if (zone.containsIndex(resolvedIndex)) {
        return zone;
      }
    }
    return zones.isEmpty ? _bioQuestZoneDefinitions.first : zones.last;
  }

  List<_ZoneMarkerPlacement> _buildZoneMarkers({
    required List<_ZoneDefinition> zones,
    required _MapLayoutCache layout,
  }) {
    if (zones.isEmpty || layout.uiPlacements.isEmpty) {
      return const [];
    }

    final placements = <_ZoneMarkerPlacement>[];
    final minSpacing = layout.nodeSize * 1.4;
    double lastY = -double.infinity;

    for (final zone in zones) {
      final startIndex = zone.startIndex.clamp(
        0,
        layout.uiPlacements.length - 1,
      );
      final anchor = layout.uiPlacements[startIndex].center;
      var y = anchor.dy - layout.nodeSize * 1.25;
      if (y < 16) {
        y = 16;
      }
      if ((y - lastY).abs() < minSpacing) {
        y = lastY + minSpacing;
      }
      placements.add(
        _ZoneMarkerPlacement(
          y: y,
          label: zone.label,
          color: zone.color,
          spriteAsset: zone.spriteAsset,
        ),
      );
      lastY = y;
    }

    return placements;
  }

  List<ParallaxLayer> _mapParallaxLayers(BuildContext context) {
    final accentColor = AppTheme.worldInfoGradient.colors.isNotEmpty
        ? AppTheme.worldInfoGradient.colors.first.withOpacity(0.45)
        : Colors.white.withOpacity(0.45);
    final screenHeight = math.max(1.0, MediaQuery.sizeOf(context).height);
    final seamCenter = _seamBlendCenterFraction.clamp(0.0, 1.0);
    final seamFraction = (_seamBlendHeight / screenHeight).clamp(0.0, 1.0);
    final halfFade = seamFraction * 0.5;
    final seamStart = (seamCenter - halfFade).clamp(0.0, 1.0);
    final seamEnd = (seamCenter + halfFade).clamp(0.0, 1.0);
    final seamColor = Colors.white.withOpacity(_seamBlendOpacity);
    final seamGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.transparent,
        seamColor,
        seamColor,
        Colors.transparent,
        Colors.transparent,
      ],
      stops: [0.0, seamStart, seamCenter, seamEnd, 1.0],
    );

    final jellySweep = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        const Color(0xFFFF8FD6).withOpacity(0.55),
        const Color(0xFF7FE8FF).withOpacity(0.45),
        Colors.transparent,
      ],
      stops: const [0.0, 0.58, 1.0],
    );

    return [
      ParallaxLayer(
        parallaxRatio: 0.004,
        idleAmplitude: 8,
        baseOffset: const Offset(0, -10),
        overscanFactor: _backgroundOverscanFactor,
        child: Image.asset(
          'assets/backgrounds/bio_crush_base_bg.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
      ParallaxLayer(
        parallaxRatio: 0.009,
        idleAmplitude: 10,
        baseOffset: const Offset(0, -12),
        overscanFactor: _backgroundOverscanFactor,
        child: Image.asset(
          'assets/backgrounds/bio_crush_layer_far_overlay.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          color: Colors.white.withOpacity(0.35),
          colorBlendMode: BlendMode.screen,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
      ParallaxLayer(
        parallaxRatio: 0.015,
        idleAmplitude: 12,
        baseOffset: const Offset(0, -8),
        overscanFactor: _backgroundOverscanFactor,
        child: Image.asset(
          'assets/backgrounds/bio_crush_layer_mid_overlay.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          color: Colors.white.withOpacity(0.4),
          colorBlendMode: BlendMode.screen,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
      ParallaxLayer(
        parallaxRatio: 0.021,
        idleAmplitude: 12,
        baseOffset: const Offset(0, -4),
        overscanFactor: _backgroundOverscanFactor,
        child: Image.asset(
          'assets/backgrounds/bio_crush_layer_near_overlay.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          color: Colors.white.withOpacity(0.35),
          colorBlendMode: BlendMode.screen,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
      ParallaxLayer(
        parallaxRatio: 0.024,
        idleAmplitude: 14,
        child: DecoratedBox(decoration: BoxDecoration(gradient: jellySweep)),
      ),
      ParallaxLayer(
        parallaxRatio: 0.026,
        idleAmplitude: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.35, -0.45),
              radius: 0.85,
              colors: [accentColor, Colors.transparent],
              stops: const [0.0, 1.0],
            ),
          ),
        ),
      ),
      ParallaxLayer(
        parallaxRatio: 0.03,
        idleAmplitude: 8,
        alignment: Alignment.bottomCenter,
        overscanFactor: 1.1,
        child: const _BottomSpriteCluster(),
      ),
      ParallaxLayer(
        parallaxRatio: 0.012,
        overscanFactor: _backgroundOverscanFactor,
        child: DecoratedBox(decoration: BoxDecoration(gradient: seamGradient)),
      ),
    ];
  }

  double _topPaddingFor(double nodeSize) {
    return math.max(_minTopPadding, nodeSize * 1.6);
  }

  double _bottomPaddingFor(double screenHeight, double nodeSize) {
    return math.max(
      _minBottomPadding,
      math.max(nodeSize * 0.85, screenHeight * 0.06),
    );
  }

  double _baseSpacing(double height, int stationCount) {
    final baseSpacing = height / (stationCount + 1);
    return baseSpacing.clamp(125.0, 190.0);
  }

  double _contentHeight(
    double height,
    int stationCount,
    double spacing,
    double topPadding,
    double bottomPadding,
  ) {
    final pathHeight =
        topPadding + math.max(0, stationCount - 1) * spacing + bottomPadding;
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
      return 10;
    }
    if (width < 420) {
      return 12;
    }
    if (width < 600) {
      return 14;
    }
    return 16;
  }

  _MapLayoutCache _resolveLayout({
    required double width,
    required double height,
    required double devicePixelRatio,
  }) {
    final worldId = widget.world.worldId;
    final stationCount = widget.world.stations.length;
    final cached = _layoutCache;
    if (cached != null &&
        cached.matches(
          worldId: worldId,
          stationCount: stationCount,
          width: width,
          height: height,
          devicePixelRatio: devicePixelRatio,
        )) {
      return cached;
    }

    final nodeSize = _nodeSize(width);
    final topPadding = _topPaddingFor(nodeSize);
    final bottomPadding = _bottomPaddingFor(height, nodeSize);
    final baseSpacing = _baseSpacing(height, stationCount);
    final boundaries = _buildEpisodeRanges();
    final episodeGapY = _episodeGapY(height, nodeSize);
    final gapOffsets = _buildEpisodeGapOffsets(
      stationCount: stationCount,
      boundaries: boundaries,
      episodeGapY: episodeGapY,
    );
    final gapCount = math.max(0, boundaries.length - 1);
    final baseContentHeight = _contentHeight(
      height,
      stationCount,
      baseSpacing,
      topPadding,
      bottomPadding,
    );
    final totalContentHeight = baseContentHeight + gapCount * episodeGapY;

    final placements = _buildNodePlacements(
      count: stationCount,
      width: width,
      spacing: baseSpacing,
      nodeSize: nodeSize,
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      contentHeight: totalContentHeight,
      gapOffsets: gapOffsets,
    );
    final globalPlacements = <MapNodePlacement>[];
    final uiPlacements = <EpisodeNodePlacement>[];
    final pathPoints = <Offset>[];

    for (final placement in placements) {
      final station = widget.world.stations[placement.index];
      globalPlacements.add(
        MapNodePlacement(
          index: placement.index,
          stationId: station.id,
          center: placement.center,
          isCheckpoint: station.isCheckpoint,
          isBoss: station.isBoss,
        ),
      );
      uiPlacements.add(
        EpisodeNodePlacement(
          globalIndex: placement.index,
          localIndex: placement.index,
          center: placement.center,
        ),
      );
      pathPoints.add(placement.center);
    }

    final decorations = <MapDecoration>[
      ...generateMapDecorations(
        world: widget.world,
        pathPoints: pathPoints,
        nodeSize: nodeSize,
        placements: globalPlacements,
        canvasSize: Size(width, totalContentHeight),
        devicePixelRatio: devicePixelRatio,
        decorationAssets: kMapDecorationSpriteAssets,
      ),
      ..._buildBottomBandDecorations(
        width: width,
        contentHeight: totalContentHeight,
        placements: globalPlacements,
        pathPoints: pathPoints,
        nodeSize: nodeSize,
      ),
    ];

    final separatorHeight = _episodeSeparatorHeight(height, nodeSize);
    final separatorDecorations = <MapDecoration>[];
    final separators = <EpisodeSeparatorLayout>[];

    if (boundaries.length > 1) {
      for (final boundary in boundaries.take(boundaries.length - 1)) {
        final endIndex = boundary.endGlobalIndex;
        final nextIndex = endIndex + 1;
        if (nextIndex >= placements.length) {
          continue;
        }
        final boundaryY =
            (placements[endIndex].center.dy + placements[nextIndex].center.dy) /
            2;
        separators.add(
          EpisodeSeparatorLayout(
            fromEpisodeIndex: boundary.episodeIndex,
            centerY: boundaryY,
            height: separatorHeight,
          ),
        );
        separatorDecorations.addAll(
          _buildSeparatorDecorations(
            width: width,
            height: separatorHeight,
            centerY: boundaryY,
            nodeSize: nodeSize,
            worldId: worldId,
            separatorIndex: boundary.episodeIndex,
          ),
        );
      }
    }

    decorations.addAll(separatorDecorations);
    decorations.sort(_decorationCompare);

    final cache = _MapLayoutCache(
      worldId: worldId,
      stationCount: stationCount,
      width: width,
      height: height,
      devicePixelRatio: devicePixelRatio,
      nodeSize: nodeSize,
      boundaries: boundaries,
      placements: globalPlacements,
      uiPlacements: uiPlacements,
      pathPoints: pathPoints,
      decorations: decorations,
      separators: separators,
      totalContentHeight: totalContentHeight,
    );
    _layoutCache = cache;
    return cache;
  }

  double _episodeSeparatorHeight(double height, double nodeSize) {
    final base = math.max(nodeSize * 1.4, height * _separatorHeightFactor);
    return base.clamp(_separatorMinHeight, _separatorMaxHeight).toDouble();
  }

  double _episodeGapY(double height, double nodeSize) {
    final base = math.max(nodeSize * 2.6, height * _episodeGapFactor);
    return base.clamp(_episodeGapMin, _episodeGapMax).toDouble();
  }

  List<double> _buildEpisodeGapOffsets({
    required int stationCount,
    required List<EpisodeBoundary> boundaries,
    required double episodeGapY,
  }) {
    if (stationCount <= 0) {
      return const [];
    }
    if (boundaries.length <= 1 || episodeGapY <= 0) {
      return List<double>.filled(stationCount, 0.0);
    }
    final boundaryEnds = boundaries
        .take(boundaries.length - 1)
        .map((boundary) => boundary.endGlobalIndex)
        .toList();
    if (boundaryEnds.isEmpty) {
      return List<double>.filled(stationCount, 0.0);
    }
    boundaryEnds.sort();

    final offsets = List<double>.filled(stationCount, 0.0);
    var gapCount = 0;
    var boundaryIndex = boundaryEnds.length - 1;
    for (var index = stationCount - 1; index >= 0; index -= 1) {
      while (boundaryIndex >= 0 && index <= boundaryEnds[boundaryIndex]) {
        gapCount += 1;
        boundaryIndex -= 1;
      }
      offsets[index] = gapCount * episodeGapY;
    }
    return offsets;
  }

  List<EpisodeBoundary> _buildEpisodeRanges() {
    final stations = widget.world.stations;
    if (stations.isEmpty) {
      return const [];
    }

    final hasCheckpoint = stations.any((station) => station.isCheckpoint);
    final boundaries = <EpisodeBoundary>[];
    if (hasCheckpoint) {
      var start = 0;
      var episodeIndex = 0;
      for (var index = 1; index < stations.length; index += 1) {
        if (stations[index].isCheckpoint) {
          if (index > start) {
            boundaries.add(
              EpisodeBoundary(
                episodeIndex: episodeIndex,
                startGlobalIndex: start,
                endGlobalIndex: index - 1,
              ),
            );
            episodeIndex += 1;
          }
          start = index;
        }
      }
      boundaries.add(
        EpisodeBoundary(
          episodeIndex: episodeIndex,
          startGlobalIndex: start,
          endGlobalIndex: stations.length - 1,
        ),
      );
    } else {
      var episodeIndex = 0;
      for (var start = 0; start < stations.length; start += _episodeChunkSize) {
        final end = math.min(
          stations.length - 1,
          start + _episodeChunkSize - 1,
        );
        boundaries.add(
          EpisodeBoundary(
            episodeIndex: episodeIndex,
            startGlobalIndex: start,
            endGlobalIndex: end,
          ),
        );
        episodeIndex += 1;
      }
    }

    return boundaries;
  }

  List<MapDecoration> _buildSeparatorDecorations({
    required double width,
    required double height,
    required double centerY,
    required double nodeSize,
    required String worldId,
    required int separatorIndex,
  }) {
    if (width <= 0 || height <= 0 || kMapDecorationSpriteAssets.isEmpty) {
      return const [];
    }

    final seed = _stableSeed('$worldId|episode_gap|$separatorIndex');
    final rng = math.Random(seed);
    final assets = kMapDecorationSpriteAssets
        .where((asset) => asset.isNotEmpty)
        .toList(growable: false);
    if (assets.isEmpty) {
      return const [];
    }
    assets.shuffle(rng);

    final count = 2 + rng.nextInt(4);
    final padding = nodeSize * 0.6;
    final zoneTop = centerY - height / 2;
    final safeRect = Rect.fromLTWH(
      padding,
      zoneTop + height * 0.18,
      math.max(0.0, width - padding * 2),
      height * 0.64,
    );
    final decorations = <MapDecoration>[];

    for (var i = 0; i < count; i += 1) {
      final asset = assets[i % assets.length];
      Offset position = Offset(
        safeRect.left + rng.nextDouble() * safeRect.width,
        safeRect.top + rng.nextDouble() * safeRect.height,
      );
      for (var attempt = 0; attempt < 6; attempt += 1) {
        final candidate = Offset(
          safeRect.left + rng.nextDouble() * safeRect.width,
          safeRect.top + rng.nextDouble() * safeRect.height,
        );
        final minDistance = nodeSize * 0.55;
        final collides = decorations.any(
          (decoration) =>
              (decoration.position - candidate).distance < minDistance,
        );
        if (!collides) {
          position = candidate;
          break;
        }
      }

      final size = nodeSize * (0.55 + rng.nextDouble() * 0.45);
      final rotation = (rng.nextDouble() - 0.5) * 0.5;
      final opacity = 0.78 + rng.nextDouble() * 0.18;
      decorations.add(
        MapDecoration(
          asset: asset,
          position: position,
          size: size,
          rotation: rotation,
          depth: 1,
          opacity: opacity,
        ),
      );
    }

    decorations.sort(_decorationCompare);
    return decorations;
  }

  List<_NodePlacement> _buildNodePlacements({
    required int count,
    required double width,
    required double spacing,
    required double nodeSize,
    required double topPadding,
    required double bottomPadding,
    required double contentHeight,
    List<double>? gapOffsets,
  }) {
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
    final minDy = topPadding + nodeRadius;
    final maxDy = contentHeight - (bottomPadding + nodeRadius);

    return List.generate(count, (index) {
      final verticalIndex = count - 1 - index;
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
      final gapOffset = (gapOffsets != null && index < gapOffsets.length)
          ? gapOffsets[index]
          : 0.0;
      var dy =
          topPadding +
          verticalIndex * spacing +
          math.sin(verticalIndex * 0.55) * spacing * 0.08 +
          gapOffset;
      dy = dy.clamp(minDy, math.max(minDy, maxDy)).toDouble();
      return _NodePlacement(index: index, center: Offset(dx, dy));
    });
  }

  List<MapDecoration> _buildBottomBandDecorations({
    required double width,
    required double contentHeight,
    required List<MapNodePlacement> placements,
    required List<Offset> pathPoints,
    required double nodeSize,
  }) {
    if (placements.isEmpty || kMapDecorationSpriteAssets.isEmpty) {
      return const [];
    }

    const bottomStart = 0.82;
    const bottomEnd = 0.98;
    const decorationCount = 6;
    const minOpacity = 0.18;
    const maxOpacity = 0.30;
    const minScale = 1.08;
    const maxScale = 1.28;
    final seed =
        _stableSeed(widget.world.worldId) ^
        placements.length ^
        pathPoints.length;
    final rng = math.Random(seed);
    final nodeRadius = nodeSize / 2;
    final keepOutRadius = nodeRadius * 1.2;
    final leftBound = nodeRadius + _nodeHorizontalSafe;
    final rightBound = width - (nodeRadius + _nodeHorizontalSafe);

    Offset candidatePosition(int index) {
      final fraction = (index + 1) / (decorationCount + 1);
      final jitter = (rng.nextDouble() - 0.5) * 0.14;
      final xFraction = (fraction + jitter).clamp(0.08, 0.92);
      final dx = (width * xFraction).clamp(leftBound, rightBound);
      final yFraction =
          bottomStart + rng.nextDouble() * (bottomEnd - bottomStart);
      final dy = contentHeight * yFraction;
      return Offset(dx, dy);
    }

    bool collides(Offset position) {
      if (_minDistanceToPolyline(position, pathPoints) < nodeSize * 0.75) {
        return true;
      }
      for (final placement in placements) {
        if ((placement.center - position).distance < keepOutRadius * 1.15) {
          return true;
        }
      }
      return false;
    }

    final assets = kMapDecorationSpriteAssets
        .where((asset) => asset.isNotEmpty)
        .toList(growable: false);
    if (assets.isEmpty) {
      return const [];
    }

    final decorations = <MapDecoration>[];

    for (var i = 0; i < decorationCount; i += 1) {
      for (var attempt = 0; attempt < 8; attempt += 1) {
        final position = candidatePosition(i + attempt);
        if (collides(position)) {
          continue;
        }
        final asset = assets[(i + attempt) % assets.length];
        final scale = minScale + rng.nextDouble() * (maxScale - minScale);
        final size = nodeSize * scale;
        final rotation = (rng.nextDouble() - 0.5) * 0.28;
        final opacity =
            minOpacity + rng.nextDouble() * (maxOpacity - minOpacity);

        decorations.add(
          MapDecoration(
            asset: asset,
            position: position,
            size: size,
            rotation: rotation,
            depth: -0.6,
            opacity: opacity,
          ),
        );
        break;
      }
    }

    return decorations;
  }

  int _decorationCompare(MapDecoration a, MapDecoration b) {
    final depthCompare = a.depth.compareTo(b.depth);
    if (depthCompare != 0) return depthCompare;
    final yCompare = a.position.dy.compareTo(b.position.dy);
    if (yCompare != 0) return yCompare;
    return a.size.compareTo(b.size);
  }

  int _stableSeed(String input) {
    var hash = 0x811c9dc5;
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  double _minDistanceToPolyline(Offset point, List<Offset> polyline) {
    if (polyline.length < 2) return double.infinity;
    var minDistance = double.infinity;
    for (var i = 0; i < polyline.length - 1; i += 1) {
      final d = _distancePointToSegment(point, polyline[i], polyline[i + 1]);
      if (d < minDistance) {
        minDistance = d;
      }
    }
    return minDistance;
  }

  double _distancePointToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final abLen2 = ab.dx * ab.dx + ab.dy * ab.dy;
    if (abLen2 == 0) {
      return (p - a).distance;
    }
    final ap = p - a;
    final t = ((ap.dx * ab.dx) + (ap.dy * ab.dy)) / abLen2;
    final clamped = t.clamp(0.0, 1.0);
    final closest = Offset(a.dx + ab.dx * clamped, a.dy + ab.dy * clamped);
    return (p - closest).distance;
  }

  double? _targetScrollOffset({
    required List<EpisodeNodePlacement> placements,
    required int currentIndex,
    required double viewportHeight,
    required EdgeInsets scrollPadding,
  }) {
    if (currentIndex < 0 || placements.isEmpty) {
      return null;
    }
    for (final placement in placements) {
      if (placement.globalIndex != currentIndex) {
        continue;
      }
      final focusOffset = viewportHeight * _initialScrollFocusFactor;
      final globalY = placement.center.dy;
      return globalY - focusOffset + scrollPadding.top;
    }
    return null;
  }

  void _ensureInitialScroll({
    required List<EpisodeNodePlacement> placements,
    required int currentIndex,
    required double viewportHeight,
    required EdgeInsets scrollPadding,
  }) {
    if (_initialScrollPerformed || _initialScrollScheduled) {
      return;
    }
    _pendingInitialScrollTarget = _targetScrollOffset(
      placements: placements,
      currentIndex: currentIndex,
      viewportHeight: viewportHeight,
      scrollPadding: scrollPadding,
    );
    _initialScrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialScrollScheduled = false;
      if (_initialScrollPerformed) {
        return;
      }
      if (!_scrollController.hasClients) {
        _ensureInitialScroll(
          placements: placements,
          currentIndex: currentIndex,
          viewportHeight: viewportHeight,
          scrollPadding: scrollPadding,
        );
        return;
      }
      final position = _scrollController.position;
      final minExtent = position.minScrollExtent;
      final maxExtent = position.maxScrollExtent;
      var target = _pendingInitialScrollTarget ?? maxExtent;
      if (!target.isFinite) {
        target = maxExtent;
      }
      final clampedTarget = target.clamp(minExtent, maxExtent).toDouble();
      _scrollController.jumpTo(clampedTarget);
      _initialScrollPerformed = true;
    });
  }
}

class _MapProgressSummary {
  const _MapProgressSummary({
    required this.completedCount,
    required this.totalStars,
    required this.totalStations,
  });

  final int completedCount;
  final int totalStars;
  final int totalStations;

  double get completionRatio =>
      totalStations <= 0 ? 0.0 : completedCount / totalStations;
  int get progressPercent => (completionRatio * 100).round();
  int get maxStars => totalStations * 3;

  static _MapProgressSummary from({
    required World world,
    required ProgressState progress,
  }) {
    var completed = 0;
    var stars = 0;
    for (final station in world.stations) {
      final record = progress.progressFor(world.worldId, station.id);
      if (record == null) {
        continue;
      }
      stars += record.bestStars;
      if (record.bestPercent >= station.passPercent) {
        completed += 1;
      }
    }
    return _MapProgressSummary(
      completedCount: completed,
      totalStars: stars,
      totalStations: world.stations.length,
    );
  }
}

class _ZoneDefinition {
  const _ZoneDefinition({
    required this.label,
    required this.startIndex,
    required this.endIndex,
    required this.color,
    required this.spriteAsset,
  });

  final String label;
  final int startIndex;
  final int endIndex;
  final Color color;
  final String spriteAsset;

  bool containsIndex(int index) => index >= startIndex && index <= endIndex;
}

class _ZoneMarkerPlacement {
  const _ZoneMarkerPlacement({
    required this.y,
    required this.label,
    required this.color,
    required this.spriteAsset,
  });

  final double y;
  final String label;
  final Color color;
  final String spriteAsset;
}

const List<_ZoneDefinition> _bioQuestZoneDefinitions = [
  _ZoneDefinition(
    label: 'Cell Foundations',
    startIndex: 0,
    endIndex: 4,
    color: Color(0xFFFF7BAA),
    spriteAsset: 'assets/sprites/unit_cells/cell_theory_icon.png',
  ),
  _ZoneDefinition(
    label: 'Cell Division',
    startIndex: 5,
    endIndex: 8,
    color: Color(0xFFB196FF),
    spriteAsset: 'assets/sprites/unit_cells/mitosis_metaphase_2n6.png',
  ),
  _ZoneDefinition(
    label: 'Membrane Kingdom',
    startIndex: 9,
    endIndex: 11,
    color: Color(0xFF6BE3FF),
    spriteAsset: 'assets/sprites/unit_membranes/membrane_structure_ring.png',
  ),
  _ZoneDefinition(
    label: 'Biochemistry Forest',
    startIndex: 12,
    endIndex: 17,
    color: Color(0xFFFFD27C),
    spriteAsset:
        'assets/sprites/unit_metabolism/macromolecule_protein_block.png',
  ),
  _ZoneDefinition(
    label: 'Sunlight Valley',
    startIndex: 18,
    endIndex: 21,
    color: Color(0xFF7CF3D8),
    spriteAsset:
        'assets/sprites/unit_metabolism/photosynthesis_overview_icon.png',
  ),
  _ZoneDefinition(
    label: 'Energy Powerhouse',
    startIndex: 22,
    endIndex: 28,
    color: Color(0xFFFF9CEB),
    spriteAsset:
        'assets/sprites/unit_metabolism/mitochondrion_ets_chemiosmosis.png',
  ),
];

const List<Color> _fallbackZoneColors = [
  Color(0xFF7CF3D8),
  Color(0xFFFF8BD3),
  Color(0xFF9F82FF),
];

const List<String> _fallbackZoneSprites = [
  'assets/sprites/unit_cells/microbe_spikeball_teal.png',
  'assets/sprites/unit_membranes/fluid_mosaic_tile.png',
  'assets/sprites/unit_metabolism/atp_token_gem.png',
];

class _MapHud extends StatelessWidget {
  const _MapHud({
    required this.world,
    required this.summary,
    required this.zone,
  });

  final World world;
  final _MapProgressSummary summary;
  final _ZoneDefinition zone;

  @override
  Widget build(BuildContext context) {
    final appBarHeight =
        AppBarTheme.of(context).toolbarHeight ?? kToolbarHeight;
    final title = world.title.isNotEmpty ? world.title : 'BioQuest Map';
    final subtitle = world.subtitle.isNotEmpty
        ? world.subtitle
        : 'Follow the biology trail.';

    return IgnorePointer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, appBarHeight + 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MapProgressBar(value: summary.completionRatio),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 360;
                final statSize = isNarrow ? 72.0 : 82.0;
                final stats = Flex(
                  direction: isNarrow ? Axis.horizontal : Axis.vertical,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MapStatCard(
                      size: statSize,
                      label: 'Stars',
                      value: summary.totalStars.toString(),
                      helper: '${summary.totalStars}/${summary.maxStars}',
                      accent: const Color(0xFFFFD770),
                      asset: 'assets/sprites/unit_metabolism/atp_token_gem.png',
                      gradient: AppTheme.unlockedStationGradient,
                    ),
                    SizedBox(
                      width: isNarrow ? 10 : 0,
                      height: isNarrow ? 0 : 10,
                    ),
                    _MapStatCard(
                      size: statSize,
                      label: 'Complete',
                      value: summary.completedCount.toString(),
                      helper:
                          '${summary.completedCount}/${summary.totalStations}',
                      accent: const Color(0xFF7CF3D8),
                      asset:
                          'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
                      gradient: AppTheme.stationCardGradient,
                    ),
                  ],
                );

                final titleBlock = _MapTitleBlock(
                  title: title,
                  subtitle: subtitle,
                  accent: zone.color,
                  asset: 'assets/branding/bioquest_quizpath_icon.png',
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleBlock,
                      const SizedBox(height: 12),
                      Align(alignment: Alignment.centerRight, child: stats),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleBlock),
                    const SizedBox(width: 12),
                    stats,
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.center,
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _MapInfoChip(
                    label: 'Current Zone',
                    value: zone.label,
                    asset: zone.spriteAsset,
                    accent: zone.color,
                  ),
                  _MapInfoChip(
                    label: 'Progress',
                    value: '${summary.progressPercent}%',
                    asset:
                        'assets/sprites/unit_metabolism/atp_accounting_calculator.png',
                    accent: AppTheme.worldInfoGradient.colors.first,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapProgressBar extends StatelessWidget {
  const _MapProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    const progressGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Color(0xFFFF8BD3),
        Color(0xFF9F82FF),
        Color(0xFF6BD9FF),
        Color(0xFF7CF3D8),
      ],
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: clamped),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, progress, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: child,
            );
          },
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: progressGradient),
          ),
        ),
      ),
    );
  }
}

class _MapTitleBlock extends StatelessWidget {
  const _MapTitleBlock({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.asset,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final String asset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    final titleGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF8BD3), Color(0xFF9F82FF), Color(0xFF6BD9FF)],
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.35),
            border: Border.all(color: accent.withOpacity(0.7), width: 2),
            boxShadow: [tokens.softShadow],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _MapSpriteIcon(
              asset: asset,
              size: 38,
              tint: Colors.white.withOpacity(0.92),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => titleGradient.createShader(bounds),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.75),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapStatCard extends StatelessWidget {
  const _MapStatCard({
    required this.label,
    required this.value,
    required this.asset,
    required this.gradient,
    required this.accent,
    this.size,
    this.helper,
  });

  final String label;
  final String value;
  final String asset;
  final Gradient gradient;
  final Color accent;
  final double? size;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;

    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
        boxShadow: [tokens.softShadow],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _MapSpriteIcon(
              asset: asset,
              size: 22,
              tint: Colors.white.withOpacity(0.95),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (helper != null) ...[
              const SizedBox(height: 2),
              Text(
                helper!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent.withOpacity(0.9),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );

    if (size == null) {
      return card;
    }
    return SizedBox(width: size, height: size, child: card);
  }
}

class _MapInfoChip extends StatelessWidget {
  const _MapInfoChip({
    required this.label,
    required this.value,
    required this.asset,
    required this.accent,
  });

  final String label;
  final String value;
  final String asset;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.pillRadius),
        border: Border.all(color: accent.withOpacity(0.45)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.black.withOpacity(0.28),
          ],
        ),
        boxShadow: [tokens.softShadow],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MapSpriteIcon(
            asset: asset,
            size: 20,
            tint: Colors.white.withOpacity(0.9),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapSpriteIcon extends StatelessWidget {
  const _MapSpriteIcon({required this.asset, required this.size, this.tint});

  final String asset;
  final double size;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: tint,
      colorBlendMode: BlendMode.screen,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }
}

class _MapZoneMarker extends StatelessWidget {
  const _MapZoneMarker({
    required this.label,
    required this.accent,
    required this.asset,
  });

  final String label;
  final Color accent;
  final String asset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MapSpriteIcon(
                asset: asset,
                size: 22,
                tint: accent.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: accent.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w700,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: 150,
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  accent.withValues(alpha: 0.9),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeSeparator extends StatelessWidget {
  const _EpisodeSeparator({
    super.key,
    required this.width,
    required this.height,
    required this.lightDirection,
    required this.nodeSize,
  });

  final double width;
  final double height;
  final Offset lightDirection;
  final double nodeSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: IgnorePointer(
        child: CustomPaint(
          painter: _EpisodePortalPainter(
            nodeSize: nodeSize,
            lightDirection: lightDirection,
          ),
        ),
      ),
    );
  }
}

class _EpisodePortalPainter extends CustomPainter {
  const _EpisodePortalPainter({
    required this.nodeSize,
    required this.lightDirection,
  });

  final double nodeSize;
  final Offset lightDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final ringRadius = math.max(
      nodeSize * 0.55,
      math.min(size.width, size.height) * 0.22,
    );
    final ringWidth = math.max(8.0, nodeSize * 0.18);
    final ringRect = Rect.fromCircle(center: center, radius: ringRadius);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth * 1.6
      ..color = Colors.white.withOpacity(0.18)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, ringWidth * 0.9);
    canvas.drawCircle(center, ringRadius, glowPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..shader = SweepGradient(
        colors: [
          const Color(0xFFFFF3E6),
          const Color(0xFF7FE8FF),
          const Color(0xFFFF8FD6),
          const Color(0xFFFFF3E6),
        ],
      ).createShader(ringRect);
    canvas.drawCircle(center, ringRadius, ringPaint);

    final innerRingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth * 0.5
      ..color = Colors.white.withOpacity(0.65);
    canvas.drawCircle(center, ringRadius * 0.72, innerRingPaint);

    final bridgeY = center.dy + ringRadius * 0.18;
    final bridgePath = Path()
      ..moveTo(size.width * 0.12, bridgeY)
      ..cubicTo(
        size.width * 0.32,
        bridgeY - ringRadius * 0.7,
        size.width * 0.68,
        bridgeY - ringRadius * 0.7,
        size.width * 0.88,
        bridgeY,
      );
    final bridgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = ringWidth * 0.7
      ..shader = AppTheme.unlockedStationGradient.createShader(
        Rect.fromLTWH(0, bridgeY - ringRadius, size.width, ringRadius * 2),
      );
    canvas.drawPath(bridgePath, bridgePaint);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = ringWidth * 0.26
      ..color = Colors.white.withOpacity(0.5);
    final highlightOffset = Offset(
      -lightDirection.dx * ringWidth * 0.35,
      -lightDirection.dy * ringWidth * 0.35,
    );
    canvas.save();
    canvas.translate(highlightOffset.dx, highlightOffset.dy);
    canvas.drawPath(bridgePath, highlightPaint);
    canvas.restore();

    final sparklePaint = Paint()..style = PaintingStyle.fill;
    final sparkleRadius = ringWidth * 0.25;
    final sparklePoints = [
      Offset(center.dx - ringRadius * 0.72, center.dy - ringRadius * 0.15),
      Offset(center.dx + ringRadius * 0.65, center.dy - ringRadius * 0.28),
      Offset(center.dx + ringRadius * 0.15, center.dy + ringRadius * 0.55),
    ];
    for (final point in sparklePoints) {
      sparklePaint.color = Colors.white.withOpacity(0.6);
      canvas.drawCircle(point, sparkleRadius, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EpisodePortalPainter oldDelegate) {
    return oldDelegate.nodeSize != nodeSize ||
        oldDelegate.lightDirection != lightDirection;
  }
}

class _NodePlacement {
  const _NodePlacement({required this.index, required this.center});

  final int index;
  final Offset center;
}

class _MapLayoutCache {
  const _MapLayoutCache({
    required this.worldId,
    required this.stationCount,
    required this.width,
    required this.height,
    required this.devicePixelRatio,
    required this.nodeSize,
    required this.boundaries,
    required this.placements,
    required this.uiPlacements,
    required this.pathPoints,
    required this.decorations,
    required this.separators,
    required this.totalContentHeight,
  });

  final String worldId;
  final int stationCount;
  final double width;
  final double height;
  final double devicePixelRatio;
  final double nodeSize;
  final List<EpisodeBoundary> boundaries;
  final List<MapNodePlacement> placements;
  final List<EpisodeNodePlacement> uiPlacements;
  final List<Offset> pathPoints;
  final List<MapDecoration> decorations;
  final List<EpisodeSeparatorLayout> separators;
  final double totalContentHeight;

  bool matches({
    required String worldId,
    required int stationCount,
    required double width,
    required double height,
    required double devicePixelRatio,
  }) {
    return this.worldId == worldId &&
        this.stationCount == stationCount &&
        this.width == width &&
        this.height == height &&
        this.devicePixelRatio == devicePixelRatio;
  }
}

class _BottomSpriteCluster extends StatelessWidget {
  const _BottomSpriteCluster();

  static const double _baseOpacity = 0.26;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final baseSize = math.min(width, 420.0) * 0.22;
        final clusterHeight = math.min(240.0, height * 0.32);

        return SizedBox(
          width: width,
          height: clusterHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: width * 0.10,
                bottom: -baseSize * 0.12,
                child: _sprite(
                  asset: 'assets/sprites/unit_cells/microbe_spikeball_blue.png',
                  size: baseSize * 0.95,
                  opacity: _baseOpacity,
                  rotation: -0.08,
                ),
              ),
              Positioned(
                left: width * 0.42,
                bottom: -baseSize * 0.04,
                child: _sprite(
                  asset:
                      'assets/sprites/unit_metabolism/mitochondrion_ets_chemiosmosis.png',
                  size: baseSize * 1.2,
                  opacity: _baseOpacity + 0.06,
                  rotation: 0.04,
                ),
              ),
              Positioned(
                right: width * 0.12,
                bottom: baseSize * 0.06,
                child: _sprite(
                  asset:
                      'assets/sprites/unit_cells/organelle_capsule_orange.png',
                  size: baseSize * 1.05,
                  opacity: _baseOpacity,
                  rotation: 0.06,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sprite({
    required String asset,
    required double size,
    required double opacity,
    required double rotation,
  }) {
    return Transform.rotate(
      angle: rotation,
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.contain,
          color: Colors.white.withOpacity(0.9),
          colorBlendMode: BlendMode.screen,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _ForegroundBubbleOverlay extends StatelessWidget {
  const _ForegroundBubbleOverlay({
    required this.scrollOffsetNotifier,
    this.parallaxFactor = 0.08,
  });

  static const double _bubbleOpacity = 0.08;

  final ValueListenable<double> scrollOffsetNotifier;
  final double parallaxFactor;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: scrollOffsetNotifier,
      builder: (context, offset, child) {
        return Transform.translate(
          offset: Offset(0, -offset * parallaxFactor),
          child: child,
        );
      },
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Image.asset(
            'assets/backgrounds/bio_crush_layer_near_overlay.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            color: const Color(0xFF8CE6FF).withOpacity(_bubbleOpacity),
            colorBlendMode: BlendMode.screen,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _StationNodeButton extends StatefulWidget {
  const _StationNodeButton({
    required this.station,
    required this.world,
    required this.progress,
    required this.highlighted,
    required this.accentColor,
    required this.size,
    required this.scrollController,
    required this.enableIdleAnimations,
    required this.depthStyle,
    required this.lightDirection,
  });

  final Station station;
  final World world;
  final ProgressState progress;
  final bool highlighted;
  final Color accentColor;
  final double size;
  final ScrollController scrollController;
  final bool enableIdleAnimations;
  final MapDepthStyleInfo depthStyle;
  final Offset lightDirection;

  @override
  State<_StationNodeButton> createState() => _StationNodeButtonState();
}

class _StationNodeButtonState extends State<_StationNodeButton> {
  final LayerLink _layerLink = LayerLink();

  @override
  Widget build(BuildContext context) {
    final depthStyle = widget.depthStyle;

    final unlocked = widget.progress.isStationUnlocked(
      widget.world,
      widget.station,
    );
    final progressRecord = widget.progress.progressFor(
      widget.world.worldId,
      widget.station.id,
    );
    final bestStars = progressRecord?.bestStars ?? 0;
    final nodeState = _resolveNodeState(unlocked, bestStars);
    final message = _lockedMessage(widget.world, widget.station);
    final badge = widget.station.isBoss
        ? StationNodeBadge.boss
        : widget.station.isCheckpoint
        ? StationNodeBadge.checkpoint
        : null;
    final titleColor = unlocked
        ? (bestStars > 0
              ? widget.accentColor.withValues(alpha: 0.95)
              : Colors.white.withValues(alpha: 0.9))
        : Colors.white.withValues(alpha: 0.5);
    void _openStationPreview() {
      _LockedTooltipController.dismiss();
      Navigator.of(context).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: StationPreviewScreen.routeName),
          builder: (_) => StationPreviewScreen(stationId: widget.station.id),
        ),
      );
    }

    final semanticsValue = _stateLabel(nodeState);

    void handleTap() {
      _LockedTooltipController.dismiss();
      if (!unlocked) {
        _LockedTooltipController.show(
          context: context,
          link: _layerLink,
          message: message,
        );
        return;
      }
      _openStationPreview();
    }

    final button = ExcludeSemantics(
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: handleTap,
          radius: widget.size * 0.7,
          containedInkWell: false,
          highlightShape: BoxShape.circle,
          excludeFromSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CompositedTransformTarget(
                link: _layerLink,
                child: StationNodeIcon(
                  state: nodeState,
                  stationAsset: widget.station.stationSpriteAsset,
                  accentColor: widget.accentColor,
                  highlighted: widget.highlighted,
                  badge: badge,
                  size: widget.size,
                  enableIdleAnimations: widget.enableIdleAnimations,
                  depthT: depthStyle.depthT,
                  lightDirection: widget.lightDirection,
                ),
              ),
              const SizedBox(height: 6),
              _NodeStars(
                stars: bestStars,
                unlocked: unlocked,
                accentColor: widget.accentColor,
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: widget.size * 1.6,
                child: Text(
                  widget.station.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final atmosphere = depthStyle.atmosphereConfig;
    final highlightFilter = widget.highlighted
        ? ColorFilter.matrix(
            buildColorMatrix(
              1.0,
              (1.0 + atmosphere.currentNodeContrastBoost).clamp(1.0, 1.25),
            ),
          )
        : null;
    Widget decoratedNode = ColorFiltered(
      colorFilter: depthStyle.colorFilter,
      child: Opacity(
        opacity: depthStyle.opacity.clamp(0.0, 1.0),
        child: button,
      ),
    );
    if (highlightFilter != null) {
      decoratedNode = ColorFiltered(
        colorFilter: highlightFilter,
        child: decoratedNode,
      );
    }

    return Semantics(
      button: true,
      label: widget.station.title,
      value: semanticsValue,
      onTap: unlocked ? _openStationPreview : handleTap,
      child: Transform.scale(
        scale: depthStyle.scale,
        alignment: Alignment.center,
        transformHitTests: true,
        child: decoratedNode,
      ),
    );
  }
}

class _NodeStars extends StatelessWidget {
  const _NodeStars({
    required this.stars,
    required this.unlocked,
    required this.accentColor,
  });

  final int stars;
  final bool unlocked;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final activeColor = unlocked
        ? (Color.lerp(accentColor, const Color(0xFFFFD770), 0.55) ??
              const Color(0xFFFFD770))
        : Colors.white.withValues(alpha: 0.25);
    final inactiveColor = Colors.white.withValues(alpha: 0.2);
    final iconSize = MediaQuery.sizeOf(context).width < 360 ? 12.0 : 14.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final filled = stars > index;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Icon(
            Icons.star_rounded,
            size: iconSize,
            color: filled ? activeColor : inactiveColor,
          ),
        );
      }),
    );
  }
}

class _LockedTooltipController {
  static OverlayEntry? _entry;

  static void show({
    required BuildContext context,
    required LayerLink link,
    required String message,
  }) {
    dismiss();
    final overlay = Overlay.of(context, rootOverlay: true);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _dismissIfActive(entry),
              ),
            ),
            CompositedTransformFollower(
              link: link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topCenter,
              followerAnchor: Alignment.bottomCenter,
              offset: const Offset(0, -8),
              child: LockedTooltipBubble(
                message: message,
                onDismissed: () => _dismissIfActive(entry),
              ),
            ),
          ],
        ),
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  static void _dismissIfActive(OverlayEntry entry) {
    if (_entry == entry) {
      dismiss();
    }
  }

  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }
}

bool _isTestEnvironment() {
  var isTest = false;
  assert(() {
    isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    return true;
  }());
  return isTest;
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

String _lockedMessage(World world, Station station) {
  final index = world.stations.indexWhere((entry) => entry.id == station.id);
  if (index <= 0) {
    return 'This station is locked for now.';
  }
  return 'Finish the previous station to unlock this.';
}

String _stateLabel(StationNodeState state) {
  switch (state) {
    case StationNodeState.unlocked:
      return 'Station unlocked';
    case StationNodeState.locked:
      return 'Station locked';
    case StationNodeState.completed1:
      return 'Station completed with 1 star';
    case StationNodeState.completed2:
      return 'Station completed with 2 stars';
    case StationNodeState.completed3:
      return 'Station completed with 3 stars';
  }
}
