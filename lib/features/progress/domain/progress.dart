import 'dart:math';

import 'package:bioquest/features/content/domain/world.dart';

enum BoosterType { hint, fiftyFifty }

class BoosterInventory {
  const BoosterInventory({required this.hints, required this.fiftyFifty});

  final int hints;
  final int fiftyFifty;

  factory BoosterInventory.initial() =>
      const BoosterInventory(hints: 1, fiftyFifty: 1);

  BoosterInventory spend(BoosterType type) {
    switch (type) {
      case BoosterType.hint:
        return hints > 0
            ? BoosterInventory(hints: hints - 1, fiftyFifty: fiftyFifty)
            : this;
      case BoosterType.fiftyFifty:
        return fiftyFifty > 0
            ? BoosterInventory(hints: hints, fiftyFifty: fiftyFifty - 1)
            : this;
    }
  }

  BoosterInventory addRewards({int hints = 0, int fiftyFifty = 0}) {
    return BoosterInventory(
      hints: this.hints + hints,
      fiftyFifty: this.fiftyFifty + fiftyFifty,
    );
  }

  Map<String, dynamic> toJson() => {'hints': hints, 'fiftyFifty': fiftyFifty};

  factory BoosterInventory.fromJson(Map<String, dynamic> json) {
    return BoosterInventory(
      hints: (json['hints'] as num?)?.toInt() ?? 0,
      fiftyFifty: (json['fiftyFifty'] as num?)?.toInt() ?? 0,
    );
  }
}

class DailyChallengeReward {
  const DailyChallengeReward({required this.hints, required this.fiftyFifty});

  static const none = DailyChallengeReward(hints: 0, fiftyFifty: 0);

  final int hints;
  final int fiftyFifty;

  factory DailyChallengeReward.fromStreak(int streakCount) {
    final bonusHint = streakCount > 0 && streakCount % 3 == 0 ? 1 : 0;
    final bonusFifty = streakCount > 0 && streakCount % 5 == 0 ? 1 : 0;
    return DailyChallengeReward(
      hints: 1 + bonusHint,
      fiftyFifty: 1 + bonusFifty,
    );
  }
}

class DailyChallengeProgress {
  const DailyChallengeProgress({
    required this.lastCompletedDates,
    required this.bestPercent,
    required this.streakCount,
    required this.lastStreakDate,
  });

  static const _legacyKey = '_global';

  final Map<String, String> lastCompletedDates;
  final double bestPercent;
  final int streakCount;
  final String? lastStreakDate;

  factory DailyChallengeProgress.empty() => const DailyChallengeProgress(
    lastCompletedDates: {},
    bestPercent: 0,
    streakCount: 0,
    lastStreakDate: null,
  );

  bool isRewardAvailable(String worldId, String todayKey) {
    final worldDate = lastCompletedDates[worldId];
    if (worldDate != null) {
      return worldDate != todayKey;
    }
    final legacyDate = lastCompletedDates[_legacyKey];
    if (legacyDate != null) {
      return legacyDate != todayKey;
    }
    return true;
  }

  int activeStreak(String todayKey) {
    final lastDate = lastStreakDate;
    if (lastDate == null) {
      return 0;
    }
    if (lastDate == todayKey || _isYesterday(lastDate, todayKey)) {
      return streakCount;
    }
    return 0;
  }

  DailyChallengeReward rewardForCompletion({
    required String worldId,
    required String todayKey,
  }) {
    if (!isRewardAvailable(worldId, todayKey)) {
      return DailyChallengeReward.none;
    }
    final nextStreak = _nextStreak(todayKey);
    return DailyChallengeReward.fromStreak(nextStreak);
  }

  DailyChallengeProgress update({
    required String worldId,
    required String completedDate,
    required double percent,
  }) {
    final nextBest = max(bestPercent, percent);
    final updatedDates = Map<String, String>.from(lastCompletedDates)
      ..remove(_legacyKey)
      ..[worldId] = completedDate;
    final nextStreak = _nextStreak(completedDate);
    return DailyChallengeProgress(
      lastCompletedDates: updatedDates,
      bestPercent: nextBest,
      streakCount: nextStreak,
      lastStreakDate: completedDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'lastCompletedDates': lastCompletedDates,
    'bestPercent': bestPercent,
    'streakCount': streakCount,
    'lastStreakDate': lastStreakDate,
  };

  factory DailyChallengeProgress.fromJson(Map<String, dynamic> json) {
    final lastCompletedDate = json['lastCompletedDate'] as String?;
    final lastCompletedDates = <String, String>{};
    final lastCompletedRaw = json['lastCompletedDates'];
    if (lastCompletedRaw is Map<String, dynamic>) {
      for (final entry in lastCompletedRaw.entries) {
        final value = entry.value;
        if (value is String) {
          lastCompletedDates[entry.key] = value;
        }
      }
    } else if (lastCompletedDate != null) {
      lastCompletedDates[_legacyKey] = lastCompletedDate;
    }

    return DailyChallengeProgress(
      lastCompletedDates: lastCompletedDates,
      bestPercent: (json['bestPercent'] as num?)?.toDouble() ?? 0,
      streakCount: (json['streakCount'] as num?)?.toInt() ?? 0,
      lastStreakDate: json['lastStreakDate'] as String?,
    );
  }

  int _nextStreak(String todayKey) {
    final lastDate = lastStreakDate;
    if (lastDate == null) {
      return 1;
    }
    if (lastDate == todayKey) {
      return streakCount;
    }
    if (_isYesterday(lastDate, todayKey)) {
      return streakCount + 1;
    }
    return 1;
  }

  bool _isYesterday(String lastKey, String todayKey) {
    try {
      final last = DateTime.parse(lastKey);
      final today = DateTime.parse(todayKey);
      final difference = today.difference(last).inDays;
      return difference == 1;
    } catch (_) {
      return false;
    }
  }
}

class AttemptLog {
  const AttemptLog({
    required this.sessionType,
    required this.sessionId,
    required this.worldId,
    required this.startedAt,
    required this.durationSeconds,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.percent,
    required this.stars,
    required this.wrongByTopic,
    required this.wrongBySubtopic,
    required this.wrongByDifficulty,
    this.stationId,
  });

  final String sessionType;
  final String sessionId;
  final String worldId;
  final String? stationId;
  final DateTime startedAt;
  final int durationSeconds;
  final int totalQuestions;
  final int correctAnswers;
  final double percent;
  final int stars;
  final Map<String, int> wrongByTopic;
  final Map<String, int> wrongBySubtopic;
  final Map<String, int> wrongByDifficulty;

  Map<String, dynamic> toJson() => {
    'sessionType': sessionType,
    'sessionId': sessionId,
    'worldId': worldId,
    'stationId': stationId,
    'startedAt': startedAt.toIso8601String(),
    'durationSeconds': durationSeconds,
    'totalQuestions': totalQuestions,
    'correctAnswers': correctAnswers,
    'percent': percent,
    'stars': stars,
    'wrongByTopic': wrongByTopic,
    'wrongBySubtopic': wrongBySubtopic,
    'wrongByDifficulty': wrongByDifficulty,
  };

  factory AttemptLog.fromJson(Map<String, dynamic> json) {
    return AttemptLog(
      sessionType: json['sessionType'] as String,
      sessionId: json['sessionId'] as String,
      worldId: json['worldId'] as String,
      stationId: json['stationId'] as String?,
      startedAt: DateTime.parse(json['startedAt'] as String),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      totalQuestions: (json['totalQuestions'] as num).toInt(),
      correctAnswers: (json['correctAnswers'] as num).toInt(),
      percent: (json['percent'] as num).toDouble(),
      stars: (json['stars'] as num).toInt(),
      wrongByTopic: Map<String, int>.from(json['wrongByTopic'] as Map),
      wrongBySubtopic: Map<String, int>.from(json['wrongBySubtopic'] as Map),
      wrongByDifficulty: Map<String, int>.from(
        json['wrongByDifficulty'] as Map,
      ),
    );
  }
}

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
  ProgressState({
    Map<String, Map<String, StationProgress>>? worldRecords,
    List<AttemptLog>? attemptLogs,
    BoosterInventory? boosters,
    DailyChallengeProgress? dailyChallenge,
  }) : _worldRecords = _freezeWorldRecords(worldRecords ?? const {}),
       attemptLogs = List<AttemptLog>.unmodifiable(attemptLogs ?? const []),
       boosters = boosters ?? BoosterInventory.initial(),
       dailyChallenge = dailyChallenge ?? DailyChallengeProgress.empty();

  const ProgressState._(
    this._worldRecords,
    this.attemptLogs,
    this.boosters,
    this.dailyChallenge,
  );

  static const _version = 2;
  static const _legacyWorldId = 'world_1';
  static const _maxAttempts = 200;

  static final ProgressState empty = ProgressState._(
    const {},
    const [],
    BoosterInventory(hints: 1, fiftyFifty: 1),
    DailyChallengeProgress.empty(),
  );

  final Map<String, Map<String, StationProgress>> _worldRecords;
  final List<AttemptLog> attemptLogs;
  final BoosterInventory boosters;
  final DailyChallengeProgress dailyChallenge;

  Map<String, Map<String, StationProgress>> get worldRecords => _worldRecords;

  StationProgress? progressFor(String worldId, String stationId) {
    return _worldRecords[worldId]?[stationId];
  }

  bool isStationUnlocked(World world, Station station) {
    final index = world.stations.indexWhere((entry) => entry.id == station.id);
    if (index == -1) {
      return false;
    }

    if (index == 0) {
      return true;
    }

    final previous = world.stations[index - 1];
    final previousProgress = progressFor(world.worldId, previous.id);
    final previousBest = previousProgress?.bestPercent ?? 0.0;
    return previousBest >= previous.passPercent;
  }

  ProgressState updateStationResult({
    required String worldId,
    required String stationId,
    required double percent,
    required int stars,
  }) {
    final previous = progressFor(worldId, stationId);
    final nextPercent = max(previous?.bestPercent ?? 0.0, percent);
    final nextStars = max(previous?.bestStars ?? 0, stars);

    if (previous != null &&
        previous.bestPercent == nextPercent &&
        previous.bestStars == nextStars) {
      return this;
    }

    final updatedWorlds = _cloneWorldRecords();
    final worldMap = updatedWorlds[worldId] ?? <String, StationProgress>{};
    worldMap[stationId] = StationProgress(
      stationId: stationId,
      bestPercent: nextPercent,
      bestStars: nextStars,
    );
    updatedWorlds[worldId] = worldMap;

    return ProgressState(
      worldRecords: updatedWorlds,
      attemptLogs: attemptLogs,
      boosters: boosters,
      dailyChallenge: dailyChallenge,
    );
  }

  ProgressState resetStations({
    required String worldId,
    required Iterable<String> stationIds,
  }) {
    if (stationIds.isEmpty) {
      return this;
    }

    final updatedWorlds = _cloneWorldRecords();
    final worldMap = updatedWorlds[worldId];
    if (worldMap == null) {
      return this;
    }

    var changed = false;
    for (final stationId in stationIds) {
      if (worldMap.remove(stationId) != null) {
        changed = true;
      }
    }

    if (!changed) {
      return this;
    }

    if (worldMap.isEmpty) {
      updatedWorlds.remove(worldId);
    } else {
      updatedWorlds[worldId] = worldMap;
    }

    return ProgressState(
      worldRecords: updatedWorlds,
      attemptLogs: attemptLogs,
      boosters: boosters,
      dailyChallenge: dailyChallenge,
    );
  }

  ProgressState logAttempt(AttemptLog attempt) {
    final updated = List<AttemptLog>.from(attemptLogs)..add(attempt);
    final trimmed = updated.length > _maxAttempts
        ? updated.sublist(updated.length - _maxAttempts)
        : updated;
    return ProgressState(
      worldRecords: _worldRecords,
      attemptLogs: trimmed,
      boosters: boosters,
      dailyChallenge: dailyChallenge,
    );
  }

  ProgressState spendBooster(BoosterType type) {
    final updated = boosters.spend(type);
    if (updated == boosters) {
      return this;
    }
    return ProgressState(
      worldRecords: _worldRecords,
      attemptLogs: attemptLogs,
      boosters: updated,
      dailyChallenge: dailyChallenge,
    );
  }

  ProgressState applyDailyChallenge({
    required String completedDate,
    required String worldId,
    required double percent,
    required bool rewardEligible,
  }) {
    final updatedDaily = dailyChallenge.update(
      worldId: worldId,
      completedDate: completedDate,
      percent: percent,
    );
    final reward = rewardEligible
        ? DailyChallengeReward.fromStreak(updatedDaily.streakCount)
        : DailyChallengeReward.none;
    final updatedBoosters = rewardEligible
        ? boosters.addRewards(
            hints: reward.hints,
            fiftyFifty: reward.fiftyFifty,
          )
        : boosters;
    return ProgressState(
      worldRecords: _worldRecords,
      attemptLogs: attemptLogs,
      boosters: updatedBoosters,
      dailyChallenge: updatedDaily,
    );
  }

  Map<String, dynamic> toJson() => {
    'version': _version,
    'worlds': _worldRecords.entries
        .map(
          (entry) => {
            'worldId': entry.key,
            'stations': entry.value.values
                .map((item) => item.toJson())
                .toList(),
          },
        )
        .toList(),
    'attempts': attemptLogs.map((entry) => entry.toJson()).toList(),
    'boosters': boosters.toJson(),
    'dailyChallenge': dailyChallenge.toJson(),
  };

  factory ProgressState.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version == 1) {
      final stations = json['stations'];
      if (stations is! List) {
        throw const FormatException('Progress stations must be a list.');
      }

      final legacyRecords = <String, StationProgress>{};
      for (final entry in stations) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException('Invalid progress entry.');
        }
        final progress = StationProgress.fromJson(entry);
        legacyRecords[progress.stationId] = progress;
      }

      return ProgressState(
        worldRecords: {_legacyWorldId: legacyRecords},
        boosters: BoosterInventory.initial(),
        dailyChallenge: DailyChallengeProgress.empty(),
      );
    }

    if (version != _version) {
      throw FormatException('Unsupported progress version "$version".');
    }

    final worlds = json['worlds'];
    if (worlds is! List) {
      throw const FormatException('Progress worlds must be a list.');
    }

    final worldRecords = <String, Map<String, StationProgress>>{};
    for (final entry in worlds) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid world progress entry.');
      }
      final worldId = entry['worldId'] as String?;
      final stations = entry['stations'];
      if (worldId == null || stations is! List) {
        throw const FormatException('Invalid world progress entry.');
      }
      final records = <String, StationProgress>{};
      for (final station in stations) {
        if (station is! Map<String, dynamic>) {
          throw const FormatException('Invalid progress entry.');
        }
        final progress = StationProgress.fromJson(station);
        records[progress.stationId] = progress;
      }
      worldRecords[worldId] = records;
    }

    final attemptsRaw = json['attempts'];
    final attemptLogs = <AttemptLog>[];
    if (attemptsRaw is List) {
      for (final entry in attemptsRaw) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        try {
          attemptLogs.add(AttemptLog.fromJson(entry));
        } catch (_) {
          continue;
        }
      }
    }

    final boostersRaw = json['boosters'];
    final dailyRaw = json['dailyChallenge'];

    return ProgressState(
      worldRecords: worldRecords,
      attemptLogs: attemptLogs,
      boosters: boostersRaw is Map<String, dynamic>
          ? BoosterInventory.fromJson(boostersRaw)
          : BoosterInventory.initial(),
      dailyChallenge: dailyRaw is Map<String, dynamic>
          ? DailyChallengeProgress.fromJson(dailyRaw)
          : DailyChallengeProgress.empty(),
    );
  }

  static Map<String, Map<String, StationProgress>> _freezeWorldRecords(
    Map<String, Map<String, StationProgress>> records,
  ) {
    final frozen = <String, Map<String, StationProgress>>{};
    for (final entry in records.entries) {
      frozen[entry.key] = Map<String, StationProgress>.unmodifiable(
        entry.value,
      );
    }
    return Map<String, Map<String, StationProgress>>.unmodifiable(frozen);
  }

  Map<String, Map<String, StationProgress>> _cloneWorldRecords() {
    final copy = <String, Map<String, StationProgress>>{};
    for (final entry in _worldRecords.entries) {
      copy[entry.key] = Map<String, StationProgress>.from(entry.value);
    }
    return copy;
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
