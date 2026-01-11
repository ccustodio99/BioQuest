import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/map/widgets/map_decorations_layer.dart';

World _worldWithStations({
  required String worldId,
  required List<Map<String, Object?>> stations,
}) {
  return World.fromJson({
    'worldId': worldId,
    'title': 'Test World',
    'subtitle': 'Decorations',
    'stations': stations,
  });
}

Map<String, Object?> _stationJson({
  required String id,
  required bool isCheckpoint,
  required bool isBoss,
  String? stationSpriteAsset,
  String? stationHeroAsset,
}) {
  return {
    'id': id,
    'title': id,
    'passPercent': 60,
    'isCheckpoint': isCheckpoint,
    'isBoss': isBoss,
    'microLesson': 'Lesson',
    'stationSpriteAsset': stationSpriteAsset,
    'stationHeroAsset': stationHeroAsset,
    'questions': [
      {
        'type': 'tf',
        'id': '${id}_q1',
        'prompt': 'Test?',
        'difficulty': 'easy',
        'answerBool': true,
        'explanation': 'Because.',
      },
    ],
  };
}

void main() {
  test('generateMapDecorations returns empty when stations have no assets', () {
    final world = _worldWithStations(
      worldId: 'empty_assets',
      stations: [
        _stationJson(id: 'a', isCheckpoint: false, isBoss: false),
        _stationJson(id: 'b', isCheckpoint: true, isBoss: false),
      ],
    );
    final placements = [
      const MapNodePlacement(
        index: 0,
        stationId: 'a',
        center: Offset(120, 900),
        isCheckpoint: false,
        isBoss: false,
      ),
      const MapNodePlacement(
        index: 1,
        stationId: 'b',
        center: Offset(220, 700),
        isCheckpoint: true,
        isBoss: false,
      ),
    ];
    final pathPoints = placements.map((p) => p.center).toList(growable: false);

    final decorations = generateMapDecorations(
      world: world,
      placements: placements,
      pathPoints: pathPoints,
      nodeSize: 84,
      canvasSize: const Size(360, 1200),
    );

    expect(decorations, isEmpty);
  });

  test(
    'generateMapDecorations is deterministic and avoids station overlap',
    () {
      const nodeSize = 86.0;
      const canvasSize = Size(420, 1400);

      final world = _worldWithStations(
        worldId: 'decor_seed',
        stations: [
          _stationJson(
            id: 's1',
            isCheckpoint: false,
            isBoss: false,
            stationSpriteAsset:
                'assets/sprites/unit_cells/amoeba_cell_green.png',
          ),
          _stationJson(
            id: 's2',
            isCheckpoint: false,
            isBoss: false,
            stationSpriteAsset:
                'assets/sprites/unit_cells/cell_cycle_checkpoints.png',
          ),
          _stationJson(
            id: 's3',
            isCheckpoint: true,
            isBoss: false,
            stationSpriteAsset:
                'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
          ),
          _stationJson(
            id: 's4',
            isCheckpoint: false,
            isBoss: false,
            stationSpriteAsset: 'assets/branding/bioquest_quizpath_icon.png',
          ),
          _stationJson(
            id: 's5',
            isCheckpoint: false,
            isBoss: true,
            stationSpriteAsset:
                'assets/sprites/unit_cells/amoeba_cell_green.png',
          ),
        ],
      );

      final placements = <MapNodePlacement>[
        const MapNodePlacement(
          index: 0,
          stationId: 's1',
          center: Offset(120, 1200),
          isCheckpoint: false,
          isBoss: false,
        ),
        const MapNodePlacement(
          index: 1,
          stationId: 's2',
          center: Offset(250, 1040),
          isCheckpoint: false,
          isBoss: false,
        ),
        const MapNodePlacement(
          index: 2,
          stationId: 's3',
          center: Offset(150, 860),
          isCheckpoint: true,
          isBoss: false,
        ),
        const MapNodePlacement(
          index: 3,
          stationId: 's4',
          center: Offset(270, 680),
          isCheckpoint: false,
          isBoss: false,
        ),
        const MapNodePlacement(
          index: 4,
          stationId: 's5',
          center: Offset(160, 500),
          isCheckpoint: false,
          isBoss: true,
        ),
      ];
      final pathPoints = placements
          .map((p) => p.center)
          .toList(growable: false);

      final first = generateMapDecorations(
        world: world,
        placements: placements,
        pathPoints: pathPoints,
        nodeSize: nodeSize,
        canvasSize: canvasSize,
      );
      final second = generateMapDecorations(
        world: world,
        placements: placements,
        pathPoints: pathPoints,
        nodeSize: nodeSize,
        canvasSize: canvasSize,
      );

      expect(first.length, greaterThan(0));
      expect(first.length, lessThanOrEqualTo(40));
      expect(second.length, first.length);

      for (var i = 0; i < first.length; i += 1) {
        expect(second[i].asset, first[i].asset);
        expect(second[i].depth, first[i].depth);
        expect(second[i].opacity, moreOrLessEquals(first[i].opacity));
        expect(second[i].rotation, moreOrLessEquals(first[i].rotation));
        expect(second[i].size, moreOrLessEquals(first[i].size));
        expect(second[i].position.dx, moreOrLessEquals(first[i].position.dx));
        expect(second[i].position.dy, moreOrLessEquals(first[i].position.dy));
      }

      final stationRects = placements
          .map(
            (p) => Rect.fromCenter(
              center: p.center,
              width: nodeSize * 1.25,
              height: nodeSize * 1.25,
            ),
          )
          .toList(growable: false);
      final decorationRects = first
          .map(
            (d) => Rect.fromCenter(
              center: d.position,
              width: d.size,
              height: d.size,
            ),
          )
          .toList(growable: false);

      for (final rect in decorationRects) {
        for (final stationRect in stationRects) {
          expect(rect.overlaps(stationRect), isFalse);
        }
      }

      for (var i = 0; i < decorationRects.length; i += 1) {
        for (var j = i + 1; j < decorationRects.length; j += 1) {
          expect(decorationRects[i].overlaps(decorationRects[j]), isFalse);
        }
      }
    },
  );
}
