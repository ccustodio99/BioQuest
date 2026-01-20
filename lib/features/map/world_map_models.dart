import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/progress/domain/progress.dart';

class WorldMapProgressSummary {
  const WorldMapProgressSummary({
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

  static WorldMapProgressSummary from({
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
    return WorldMapProgressSummary(
      completedCount: completed,
      totalStars: stars,
      totalStations: world.stations.length,
    );
  }
}

class ZoneDefinition {
  const ZoneDefinition({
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

List<ZoneDefinition> resolveZoneDefinitions(World world) {
  final totalStations = world.stations.length;
  if (totalStations <= 0) {
    return const [];
  }

  final resolved = <ZoneDefinition>[];
  for (final zone in _bioQuestZoneDefinitions) {
    if (zone.startIndex >= totalStations) {
      break;
    }
    final endIndex = math.min(zone.endIndex, totalStations - 1);
    resolved.add(
      ZoneDefinition(
        label: zone.label,
        startIndex: zone.startIndex,
        endIndex: endIndex,
        color: zone.color,
        spriteAsset: zone.spriteAsset,
      ),
    );
  }

  if (resolved.isEmpty) {
    return [
      ZoneDefinition(
        label: 'Zone 1',
        startIndex: 0,
        endIndex: totalStations - 1,
        color: _fallbackZoneColors.first,
        spriteAsset: _fallbackZoneSprites.first,
      ),
    ];
  }

  var lastEnd = resolved.last.endIndex;
  var zoneIndex = resolved.length;
  while (lastEnd < totalStations - 1) {
    final startIndex = lastEnd + 1;
    final endIndex = math.min(
      startIndex + _fallbackZoneSize - 1,
      totalStations - 1,
    );
    resolved.add(
      ZoneDefinition(
        label: 'Zone ${zoneIndex + 1}',
        startIndex: startIndex,
        endIndex: endIndex,
        color: _fallbackZoneColors[zoneIndex % _fallbackZoneColors.length],
        spriteAsset:
            _fallbackZoneSprites[zoneIndex % _fallbackZoneSprites.length],
      ),
    );
    lastEnd = endIndex;
    zoneIndex += 1;
  }

  return resolved;
}

ZoneDefinition zoneForIndex(List<ZoneDefinition> zones, int index) {
  if (zones.isEmpty) {
    return _bioQuestZoneDefinitions.first;
  }
  final resolvedIndex = index < 0 ? 0 : index;
  for (final zone in zones) {
    if (zone.containsIndex(resolvedIndex)) {
      return zone;
    }
  }
  return zones.last;
}

ZoneDefinition currentZoneForProgress(
  World world,
  ProgressState progress,
  List<ZoneDefinition> zones,
) {
  var currentIndex = 0;
  for (var i = 0; i < world.stations.length; i += 1) {
    final station = world.stations[i];
    final record = progress.progressFor(world.worldId, station.id);
    final bestPercent = record?.bestPercent ?? 0.0;
    if (bestPercent < station.passPercent) {
      currentIndex = i;
      break;
    }
    currentIndex = i;
  }
  return zoneForIndex(zones, currentIndex);
}

const List<ZoneDefinition> _bioQuestZoneDefinitions = [
  ZoneDefinition(
    label: 'Cell Foundations',
    startIndex: 0,
    endIndex: 4,
    color: Color(0xFFFF7BAA),
    spriteAsset: 'assets/sprites/unit_cells/cell_theory_icon.png',
  ),
  ZoneDefinition(
    label: 'Cell Division',
    startIndex: 5,
    endIndex: 8,
    color: Color(0xFFB196FF),
    spriteAsset: 'assets/sprites/unit_cells/mitosis_metaphase_2n6.png',
  ),
  ZoneDefinition(
    label: 'Membrane Kingdom',
    startIndex: 9,
    endIndex: 11,
    color: Color(0xFF6BE3FF),
    spriteAsset: 'assets/sprites/unit_membranes/membrane_structure_ring.png',
  ),
  ZoneDefinition(
    label: 'Biochemistry Forest',
    startIndex: 12,
    endIndex: 17,
    color: Color(0xFFFFD27C),
    spriteAsset:
        'assets/sprites/unit_metabolism/macromolecule_protein_block.png',
  ),
  ZoneDefinition(
    label: 'Sunlight Valley',
    startIndex: 18,
    endIndex: 21,
    color: Color(0xFF7CF3D8),
    spriteAsset:
        'assets/sprites/unit_metabolism/photosynthesis_overview_icon.png',
  ),
  ZoneDefinition(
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

const int _fallbackZoneSize = 5;
