import 'dart:math';

import 'package:bioquest/features/content/domain/world.dart';

class StationProgress {
  const StationProgress({
    required this.stationId,
    required this.bestPercent,
    required this.bestStars,
  });

  final String stationId;
  final double bestPercent;
  final int bestStars;

  factory StationProgress.fromJson(Map<String, dynamic> json) {
    final stationId = json['stationId'] as String?;
    final bestPercent = json['bestPercent'];
    final bestStars = json['bestStars'];

    if (stationId == null ||
        bestPercent is! num ||
        bestStars is! int ||
        bestStars < 0) {
      throw const FormatException('Invalid station progress entry.');
    }

    return StationProgress(
      stationId: stationId,
      bestPercent: bestPercent.toDouble(),
      bestStars: bestStars,
    );
  }

  Map<String, dynamic> toJson() => {
    'stationId': stationId,
    'bestPercent': bestPercent,
    'bestStars': bestStars,
  };
}

class ProgressState {
  ProgressState({Map<String, StationProgress>? records})
    : _records = Map<String, StationProgress>.unmodifiable(records ?? const {});

  const ProgressState._(this._records);

  static const _version = 1;

  static final ProgressState empty = ProgressState._(const {});

  final Map<String, StationProgress> _records;

  Map<String, StationProgress> get records => _records;

  StationProgress? progressFor(String stationId) => _records[stationId];

  bool isStationUnlocked(World world, Station station) {
    final index = world.stations.indexWhere((entry) => entry.id == station.id);
    if (index == -1) {
      return false;
    }

    if (index == 0) {
      return true;
    }

    final previous = world.stations[index - 1];
    final previousProgress = progressFor(previous.id);
    final previousBest = previousProgress?.bestPercent ?? 0.0;
    return previousBest >= previous.passPercent;
  }

  ProgressState updateStationResult({
    required String stationId,
    required double percent,
    required int stars,
  }) {
    final previous = progressFor(stationId);
    final nextPercent = max(previous?.bestPercent ?? 0.0, percent);
    final nextStars = max(previous?.bestStars ?? 0, stars);

    if (previous != null &&
        previous.bestPercent == nextPercent &&
        previous.bestStars == nextStars) {
      return this;
    }

    final updated = Map<String, StationProgress>.from(_records);
    updated[stationId] = StationProgress(
      stationId: stationId,
      bestPercent: nextPercent,
      bestStars: nextStars,
    );

    return ProgressState(records: updated);
  }

  Map<String, dynamic> toJson() => {
    'version': _version,
    'stations': _records.values.map((entry) => entry.toJson()).toList(),
  };

  factory ProgressState.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version != _version) {
      throw FormatException('Unsupported progress version "$version".');
    }

    final stations = json['stations'];
    if (stations is! List) {
      throw const FormatException('Progress stations must be a list.');
    }

    final records = <String, StationProgress>{};
    for (final entry in stations) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid progress entry.');
      }
      final progress = StationProgress.fromJson(entry);
      records[progress.stationId] = progress;
    }

    return ProgressState(records: records);
  }

  static int starsFor(double percent, double passPercent) {
    if (percent >= 90) {
      return 3;
    }
    if (percent >= 75) {
      return 2;
    }
    if (percent >= passPercent) {
      return 1;
    }
    return 0;
  }
}
