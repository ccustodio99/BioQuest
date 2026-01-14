import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:bioquest/features/map/map_depth_model.dart';

import 'package:bioquest/features/content/domain/world.dart';

@immutable
class MapDecoration {
  const MapDecoration({
    required this.asset,
    required this.position,
    required this.size,
    required this.rotation,
    required this.depth,
    required this.opacity,
  });

  final String asset;
  final Offset position;
  final double size;
  final double rotation;

  /// Negative values render "behind" the path, non-negative render "above".
  final double depth;
  final double opacity;
}

@immutable
class MapNodePlacement {
  const MapNodePlacement({
    required this.index,
    required this.stationId,
    required this.center,
    required this.isCheckpoint,
    required this.isBoss,
  });

  final int index;
  final String stationId;
  final Offset center;
  final bool isCheckpoint;
  final bool isBoss;
}

/// Generates a small, deterministic set of decorative sprites placed around the
/// map path (Candy Crush-style landmarks + small props).
///
/// Placement strategy (high level):
/// - Pick anchor segments (start, checkpoint if present, end/boss).
/// - Sample points along path segments and offset perpendicular to the path.
/// - Reject candidates that collide with stations, other decorations, or the
///   "path tube" (a minimum distance from the polyline centerline).
List<MapDecoration> generateMapDecorations({
  required World world,
  required List<MapNodePlacement> placements,
  required List<Offset> pathPoints,
  required double nodeSize,
  required Size canvasSize,
  List<String> decorationAssets = const [],
  double devicePixelRatio = 1.0,
}) {
  if (pathPoints.length < 2 || placements.isEmpty) {
    return const [];
  }

  final stationAssets = world.stations
      .map((station) => station.stationHeroAsset ?? station.stationSpriteAsset)
      .whereType<String>()
      .toSet();
  final assetPool = <String>{
    ...stationAssets,
    ...decorationAssets.where((asset) => asset.isNotEmpty),
  };
  if (assetPool.isEmpty) {
    return const [];
  }

  final seed = _buildDecorationSeed(
    worldId: world.worldId,
    placements: placements,
  );
  final rng = math.Random(seed);
  final assets = assetPool.toList(growable: false)..sort();
  assets.shuffle(rng);
  final assetPicker = _AssetCycler(assets);
  final landmarkAssets =
      (stationAssets.isEmpty ? assetPool : stationAssets).toList()
        ..sort()
        ..shuffle(rng);
  final landmarkPicker = _AssetCycler(landmarkAssets);

  final canvasRect = Offset.zero & canvasSize;
  final edgePadding = math.max(10.0, nodeSize * 0.2);
  final safeRect = canvasRect.deflate(edgePadding);

  final stationRects = placements
      .map(
        (placement) => Rect.fromCenter(
          center: placement.center,
          width: nodeSize * 1.25,
          height: nodeSize * 1.25,
        ),
      )
      .toList(growable: false);

  final occupied = <Rect>[...stationRects];

  final pathThicknessApprox = math.max(18.0, nodeSize * 0.30);

  final decorations = <MapDecoration>[];
  final maxTotal = 40;

  int segmentForStationIndex(int stationIndex) {
    if (pathPoints.length < 2) return 0;
    return (stationIndex - 1).clamp(0, pathPoints.length - 2);
  }

  int checkpointStationIndex() {
    for (final placement in placements) {
      if (placement.isCheckpoint) return placement.index;
    }
    return -1;
  }

  int bossStationIndex() {
    for (final placement in placements.reversed) {
      if (placement.isBoss) return placement.index;
    }
    return -1;
  }

  bool tryAddDecoration({
    required int segmentIndex,
    required double minSize,
    required double maxSize,
    required bool preferBehindPath,
    required double offsetMinFactor,
    required double offsetMaxFactor,
    required int maxTries,
    String? forcedAsset,
  }) {
    final chosenAsset = forcedAsset ?? assetPicker.next();

    for (var attempt = 0; attempt < maxTries; attempt += 1) {
      final size = _nextInRange(rng, minSize, maxSize);
      final collisionPadding =
          _nextInRange(rng, 6, 12) * devicePixelRatio.clamp(1.0, 3.0);

      final candidate = _candidateNearSegment(
        rng: rng,
        segmentIndex: segmentIndex,
        pathPoints: pathPoints,
        nodeSize: nodeSize,
        size: size,
        offsetMinFactor: offsetMinFactor,
        offsetMaxFactor: offsetMaxFactor,
      );
      if (candidate == null) {
        continue;
      }

      final rect = Rect.fromCenter(
        center: candidate.position,
        width: size,
        height: size,
      );
      if (!safeRect.contains(rect.topLeft) ||
          !safeRect.contains(rect.bottomRight)) {
        continue;
      }

      final minPathDistance = pathThicknessApprox * 0.8 + size * 0.4;
      if (_minDistanceToPolyline(candidate.position, pathPoints) <
          minPathDistance) {
        continue;
      }

      final paddedRect = rect.inflate(collisionPadding);
      var collides = false;
      for (final blocked in occupied) {
        if (paddedRect.overlaps(blocked.inflate(collisionPadding))) {
          collides = true;
          break;
        }
      }
      if (collides) {
        continue;
      }

      final behindPath = preferBehindPath
          ? rng.nextDouble() < 0.7
          : rng.nextDouble() < 0.45;
      final rotation = candidate.rotation + _nextInRange(rng, -0.18, 0.18);
      final opacity = behindPath
          ? _nextInRange(rng, 0.82, 0.94)
          : _nextInRange(rng, 0.92, 1.0);

      decorations.add(
        MapDecoration(
          asset: chosenAsset,
          position: candidate.position,
          size: size,
          rotation: rotation,
          depth: behindPath ? -1 : 1,
          opacity: opacity,
        ),
      );
      occupied.add(paddedRect);
      return true;
    }
    return false;
  }

  final startSegment = 0;
  final checkpointIndex = checkpointStationIndex();
  final checkpointSegment = checkpointIndex >= 0
      ? segmentForStationIndex(checkpointIndex)
      : 0;
  final bossIndex = bossStationIndex();
  final endStationIndex = bossIndex >= 0 ? bossIndex : placements.last.index;
  final endSegment = segmentForStationIndex(endStationIndex);

  final landmarkSegments = <int>{startSegment, checkpointSegment, endSegment};
  if (pathPoints.length > 4) {
    final midSegment = ((pathPoints.length - 2) / 2).floor();
    landmarkSegments.add(midSegment);
  }
  final landmarkSegmentList = landmarkSegments.toList()..sort();

  // 1) Landmarks: larger sprites near key beats (start/checkpoint/end).
  for (final segmentIndex in landmarkSegmentList) {
    if (decorations.length >= maxTotal) break;
    tryAddDecoration(
      segmentIndex: segmentIndex,
      minSize: nodeSize * 1.05,
      maxSize: nodeSize * 1.45,
      preferBehindPath: true,
      offsetMinFactor: 0.9,
      offsetMaxFactor: 1.65,
      maxTries: 26,
      forcedAsset: landmarkPicker.next(),
    );
  }

  // 2) Small props: scattered along random segments.
  final desiredSmallProps = _nextIntInRange(rng, 18, 30);
  final maxSmallProps = math.max(0, maxTotal - decorations.length);
  final smallPropsCount = math.min(desiredSmallProps, maxSmallProps);
  for (var i = 0; i < smallPropsCount; i += 1) {
    if (decorations.length >= maxTotal) break;
    final segmentIndex = rng.nextInt(pathPoints.length - 1);
    tryAddDecoration(
      segmentIndex: segmentIndex,
      minSize: nodeSize * 0.5,
      maxSize: nodeSize * 0.95,
      preferBehindPath: false,
      offsetMinFactor: 0.7,
      offsetMaxFactor: 1.75,
      maxTries: 24,
      forcedAsset: assetPicker.next(),
    );
  }

  // 3) Optional clusters near landmarks (3-5 small props nearby).
  if (decorations.isNotEmpty && decorations.length < maxTotal) {
    final landmarkCandidates = decorations
        .toList(growable: false)
        .sorted((a, b) => b.size.compareTo(a.size))
        .take(3)
        .toList(growable: false);

    for (final landmark in landmarkCandidates) {
      if (decorations.length >= maxTotal) break;
      final clusterCount = _nextIntInRange(rng, 3, 5);
      for (
        var i = 0;
        i < clusterCount && decorations.length < maxTotal;
        i += 1
      ) {
        final forcedAsset = assetPicker.next();
        for (
          var attempt = 0;
          attempt < 18 && decorations.length < maxTotal;
          attempt += 1
        ) {
          final size = _nextInRange(rng, nodeSize * 0.48, nodeSize * 0.82);
          final angle = _nextInRange(rng, 0, math.pi * 2);
          final radius = _nextInRange(rng, nodeSize * 0.65, nodeSize * 1.25);
          final position =
              landmark.position +
              Offset(math.cos(angle), math.sin(angle)) * radius;
          final rect = Rect.fromCenter(
            center: position,
            width: size,
            height: size,
          );
          if (!safeRect.contains(rect.topLeft) ||
              !safeRect.contains(rect.bottomRight)) {
            continue;
          }
          final minPathDistance = pathThicknessApprox * 0.8 + size * 0.4;
          if (_minDistanceToPolyline(position, pathPoints) < minPathDistance) {
            continue;
          }
          final collisionPadding =
              _nextInRange(rng, 6, 12) * devicePixelRatio.clamp(1.0, 3.0);
          final paddedRect = rect.inflate(collisionPadding);
          var collides = false;
          for (final blocked in occupied) {
            if (paddedRect.overlaps(blocked.inflate(collisionPadding))) {
              collides = true;
              break;
            }
          }
          if (collides) {
            continue;
          }

          final behindPath = rng.nextDouble() < 0.35;
          decorations.add(
            MapDecoration(
              asset: forcedAsset,
              position: position,
              size: size,
              rotation: _nextInRange(rng, -0.35, 0.35),
              depth: behindPath ? -1 : 1,
              opacity: behindPath ? _nextInRange(rng, 0.84, 0.96) : 1.0,
            ),
          );
          occupied.add(paddedRect);
          break;
        }
      }
    }
  }

  // Deterministic paint order helps keep results stable across rebuilds.
  decorations.sort((a, b) {
    final depthCompare = a.depth.compareTo(b.depth);
    if (depthCompare != 0) return depthCompare;
    final yCompare = a.position.dy.compareTo(b.position.dy);
    if (yCompare != 0) return yCompare;
    return a.size.compareTo(b.size);
  });

  return decorations;
}

class MapDecorationsLayer extends StatelessWidget {
  const MapDecorationsLayer({
    super.key,
    required this.decorations,
    required this.animation,
    required this.enableIdleAnimations,
    required this.renderBehindPath,
    required this.depthModel,
    this.yOffset = 0.0,
  });

  final List<MapDecoration> decorations;
  final Animation<double> animation;
  final bool enableIdleAnimations;
  final bool renderBehindPath;
  final MapDepthModel depthModel;
  final double yOffset;

  @override
  Widget build(BuildContext context) {
    if (decorations.isEmpty) {
      return const SizedBox.shrink();
    }

    final layerDecorations = decorations
        .where(
          (decoration) =>
              renderBehindPath ? decoration.depth < 0 : decoration.depth >= 0,
        )
        .toList(growable: false);
    if (layerDecorations.isEmpty) {
      return const SizedBox.shrink();
    }

    Widget buildStack(double t) {
      final maxSize = layerDecorations.fold<double>(
        0,
        (value, decoration) => math.max(value, decoration.size),
      );

      return RepaintBoundary(
        child: IgnorePointer(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final decoration in layerDecorations)
                _MapDecorationSprite(
                  decoration: decoration,
                  maxDecorationSize: maxSize,
                  animationT: t,
                  animate: enableIdleAnimations,
                  depthStyle: depthModel.styleInfoForY(
                    decoration.position.dy + yOffset,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (!enableIdleAnimations) {
      return buildStack(0.0);
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => buildStack(animation.value),
    );
  }
}

class _MapDecorationSprite extends StatelessWidget {
  const _MapDecorationSprite({
    required this.decoration,
    required this.maxDecorationSize,
    required this.animationT,
    required this.animate,
    required this.depthStyle,
  });

  final MapDecoration decoration;
  final double maxDecorationSize;
  final double animationT;
  final bool animate;
  final MapDepthStyleInfo depthStyle;

  @override
  Widget build(BuildContext context) {
    final phase = _phaseFor(decoration.asset, decoration.position);
    final wobble = animate ? math.sin(animationT * math.pi * 2 + phase) : 0.0;
    final bob = animate ? wobble * math.min(8.0, decoration.size * 0.08) : 0.0;
    final drift = animate
        ? math.cos(animationT * math.pi * 2 * 0.7 + phase) *
              math.min(4.0, decoration.size * 0.04)
        : 0.0;
    final rotate = decoration.rotation + (animate ? wobble * 0.05 : 0.0);
    final isLandmark = decoration.size >= maxDecorationSize * 0.82;
    final style = depthStyle;

    final atmosphere = style.atmosphereConfig;
    final fadeFactor = (style.depthT * atmosphere.decorationFadeStrength).clamp(
      0.0,
      1.0,
    );
    final decorationOpacity = (decoration.opacity * (1.0 - fadeFactor * 0.6))
        .clamp(0.0, 1.0);
    final combinedOpacity = (decorationOpacity * style.opacity).clamp(0.0, 1.0);
    final filteredSprite = ColorFiltered(
      colorFilter: style.colorFilter,
      child: Opacity(
        opacity: combinedOpacity,
        child: _DecorationSprite(
          asset: decoration.asset,
          size: decoration.size,
          showGlow: isLandmark,
        ),
      ),
    );
    final shouldBlur =
        decoration.size >= maxDecorationSize * 0.82 &&
        style.depthT <= 0.28 &&
        style.blurSigma > 0.2;

    final fadeSaturation = (1.0 - fadeFactor * 0.45).clamp(0.45, 1.0);
    final fadeContrast = (1.0 - fadeFactor * 0.25).clamp(0.7, 1.0);
    final fadeFilter = ColorFilter.matrix(
      buildColorMatrix(fadeSaturation, fadeContrast),
    );
    final decorationSprite = ColorFiltered(
      colorFilter: fadeFilter,
      child: filteredSprite,
    );

    final spriteWithBlur = shouldBlur
        ? ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: style.blurSigma,
              sigmaY: style.blurSigma,
            ),
            child: decorationSprite,
          )
        : decorationSprite;

    return Positioned(
      left: decoration.position.dx - decoration.size / 2,
      top: decoration.position.dy - decoration.size / 2,
      child: Transform.translate(
        offset: Offset(drift, bob),
        child: Transform.rotate(
          angle: rotate,
          child: Transform.scale(
            scale: style.scale,
            alignment: Alignment.center,
            child: spriteWithBlur,
          ),
        ),
      ),
    );
  }
}

class _DecorationSprite extends StatelessWidget {
  const _DecorationSprite({
    required this.asset,
    required this.size,
    required this.showGlow,
  });

  final String asset;
  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame == null && !wasSynchronouslyLoaded) {
          return const SizedBox.shrink();
        }

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (showGlow)
              Container(
                width: size * 0.95,
                height: size * 0.95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.16),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB4F0FF).withValues(alpha: 0.20),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),
            ClipOval(child: child),
          ],
        );
      },
    );
  }
}

int _buildDecorationSeed({
  required String worldId,
  required List<MapNodePlacement> placements,
}) {
  final stationIds = placements.map((p) => p.stationId).join('|');
  final worldHash = _fnv1a32(worldId);
  final stationHash = _fnv1a32(stationIds);
  return (worldHash ^ stationHash) & 0x7fffffff;
}

int _fnv1a32(String input) {
  var hash = 0x811c9dc5;
  for (final codeUnit in input.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

double _nextInRange(math.Random rng, double min, double max) {
  return min + (max - min) * rng.nextDouble();
}

int _nextIntInRange(math.Random rng, int minInclusive, int maxInclusive) {
  if (maxInclusive <= minInclusive) return minInclusive;
  return minInclusive + rng.nextInt(maxInclusive - minInclusive + 1);
}

double _phaseFor(String asset, Offset position) {
  final packed =
      '${asset}_'
      '${(position.dx * 10).round()}_'
      '${(position.dy * 10).round()}';
  final hash = _fnv1a32(packed);
  return (hash / 0xffffffff) * math.pi * 2;
}

_CandidateDecoration? _candidateNearSegment({
  required math.Random rng,
  required int segmentIndex,
  required List<Offset> pathPoints,
  required double nodeSize,
  required double size,
  required double offsetMinFactor,
  required double offsetMaxFactor,
}) {
  if (pathPoints.length < 2) return null;
  final i = segmentIndex.clamp(0, pathPoints.length - 2);
  final start = pathPoints[i];
  final end = pathPoints[i + 1];
  final vector = end - start;
  final length = vector.distance;
  if (length <= 0.001) {
    return null;
  }

  final dir = vector / length;
  final perp = Offset(-dir.dy, dir.dx);
  final t = _nextInRange(rng, 0.35, 0.65);
  final base = Offset.lerp(start, end, t)!;
  final side = rng.nextBool() ? 1.0 : -1.0;
  final offsetDistance =
      _nextInRange(rng, offsetMinFactor, offsetMaxFactor) * nodeSize;

  final jitterAlong = _nextInRange(rng, -0.18, 0.18) * nodeSize;
  final jitterPerp = _nextInRange(rng, -0.12, 0.12) * nodeSize;

  final position =
      base +
      perp * (offsetDistance * side) +
      dir * jitterAlong +
      perp * jitterPerp;

  final baseRotation =
      _nextInRange(rng, -0.30, 0.30) + (side < 0 ? -0.08 : 0.08);

  return _CandidateDecoration(position: position, rotation: baseRotation);
}

class _CandidateDecoration {
  const _CandidateDecoration({required this.position, required this.rotation});

  final Offset position;
  final double rotation;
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

class _AssetCycler {
  _AssetCycler(this._assets) : _index = 0;

  final List<String> _assets;
  int _index;

  String next() {
    if (_assets.isEmpty) {
      return '';
    }
    final asset = _assets[_index];
    _index = (_index + 1) % _assets.length;
    return asset;
  }
}

extension on List<MapDecoration> {
  List<MapDecoration> sorted(
    int Function(MapDecoration a, MapDecoration b) compare,
  ) {
    final copy = toList(growable: false);
    copy.sort(compare);
    return copy;
  }
}
