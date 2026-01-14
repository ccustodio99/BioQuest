import 'package:flutter/material.dart';

import 'package:bioquest/features/map/widgets/map_decorations_layer.dart';

@immutable
class EpisodeNodePlacement {
  const EpisodeNodePlacement({
    required this.globalIndex,
    required this.localIndex,
    required this.center,
  });

  final int globalIndex;
  final int localIndex;
  final Offset center;
}

@immutable
class EpisodeBoundary {
  const EpisodeBoundary({
    required this.episodeIndex,
    required this.startGlobalIndex,
    required this.endGlobalIndex,
  });

  final int episodeIndex;
  final int startGlobalIndex;
  final int endGlobalIndex;

  int get stationCount => endGlobalIndex - startGlobalIndex + 1;
}

@immutable
class EpisodeLayout {
  const EpisodeLayout({
    required this.episodeIndex,
    required this.startStationIndex,
    required this.localPlacements,
    required this.uiPlacements,
    required this.pathPoints,
    required this.decorations,
    required this.islandHeight,
    required this.yOffset,
  });

  final int episodeIndex;
  final int startStationIndex;
  final List<MapNodePlacement> localPlacements;
  final List<EpisodeNodePlacement> uiPlacements;
  final List<Offset> pathPoints;
  final List<MapDecoration> decorations;
  final double islandHeight;
  final double yOffset;

  int get stationCount => localPlacements.length;
}

@immutable
class EpisodeSeparatorLayout {
  const EpisodeSeparatorLayout({
    required this.fromEpisodeIndex,
    required this.yOffset,
    required this.height,
    required this.decorations,
  });

  final int fromEpisodeIndex;
  final double yOffset;
  final double height;
  final List<MapDecoration> decorations;
}
