import 'package:flutter/material.dart';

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
class EpisodeSeparatorLayout {
  const EpisodeSeparatorLayout({
    required this.fromEpisodeIndex,
    required this.centerY,
    required this.height,
  });

  final int fromEpisodeIndex;
  final double centerY;
  final double height;

  double get yOffset => centerY - height / 2;
}
