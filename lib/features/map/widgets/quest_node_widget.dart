import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/widgets/station_node_icon.dart';

class QuestNodeWidget extends StatelessWidget {
  const QuestNodeWidget({
    super.key,
    required this.station,
    required this.unlocked,
    required this.bestStars,
    required this.accentColor,
    required this.size,
    required this.highlighted,
    required this.onTap,
    required this.enableIdleAnimations,
  });

  final Station station;
  final bool unlocked;
  final int bestStars;
  final Color accentColor;
  final double size;
  final bool highlighted;
  final VoidCallback onTap;
  final bool enableIdleAnimations;

  @override
  Widget build(BuildContext context) {
    final nodeState = _resolveNodeState(unlocked, bestStars);
    final badge = station.isBoss
        ? StationNodeBadge.boss
        : station.isCheckpoint
        ? StationNodeBadge.checkpoint
        : null;
    final semanticValue = _stateLabel(nodeState);
    final titleColor = unlocked
        ? Colors.white.withValues(alpha: 0.9)
        : Colors.white.withValues(alpha: 0.5);
    final lightDirection = const Offset(-0.35, -0.8);

    Widget nodeIcon = StationNodeIcon(
      state: nodeState,
      stationAsset: station.stationSpriteAsset,
      accentColor: accentColor,
      highlighted: highlighted,
      badge: badge,
      size: size,
      enableIdleAnimations: enableIdleAnimations,
      depthT: 0.0,
      lightDirection: lightDirection,
    );

    if (!unlocked) {
      nodeIcon = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 1.4, sigmaY: 1.4),
        child: nodeIcon,
      );
    }

    return Semantics(
      button: true,
      label: station.title,
      value: semanticValue,
      onTap: onTap,
      container: true,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onTap,
          radius: size * 0.8,
          containedInkWell: false,
          highlightShape: BoxShape.circle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              nodeIcon,
              const SizedBox(height: 6),
              _NodeStars(
                stars: bestStars,
                unlocked: unlocked,
                accentColor: accentColor,
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: size * 1.6,
                child: Text(
                  station.title,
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
