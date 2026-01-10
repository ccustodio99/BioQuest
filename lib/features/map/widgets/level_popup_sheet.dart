import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/map/widgets/level_popup_bubble.dart';

class LevelPopupSheet extends StatelessWidget {
  const LevelPopupSheet({
    super.key,
    required this.station,
    required this.bestPercent,
    required this.bestStars,
    required this.onStart,
  });

  final Station station;
  final double bestPercent;
  final int bestStars;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: LevelPopupBubble(
          station: station,
          bestPercent: bestPercent,
          bestStars: bestStars,
          onStart: onStart,
          showPointer: false,
          minWidth: 0,
          maxWidth: double.infinity,
        ),
      ),
    );
  }
}
