import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/glossy_overlay.dart';

enum StationNodeState { unlocked, locked, completed1, completed2, completed3 }

class StationNodeIcon extends StatelessWidget {
  const StationNodeIcon({
    super.key,
    required this.state,
    this.size,
    this.highlighted = false,
  });

  final StationNodeState state;
  final double? size;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? _responsiveSize(context);
    final gradient = state == StationNodeState.locked
        ? AppTheme.lockedStationGradient
        : AppTheme.candyPulseGradient;

    final borderColor = highlighted ? Colors.white : Colors.white54;
    final assetPath = _nodeAssets[state]!;
    final baseImage = Image.asset(
      assetPath,
      width: resolvedSize * 0.75,
      height: resolvedSize * 0.75,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    final imageWidget = state == StationNodeState.locked
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
            child: baseImage,
          )
        : baseImage;

    final glowOpacity = highlighted ? 0.32 : 0.0;
    final glowBlur = highlighted ? 28.0 : 0.0;
    final glowSpread = highlighted ? 2.4 : 0.0;

    return Semantics(
      label: _stateLabel(state),
      image: true,
      child: AnimatedScale(
        scale: highlighted ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOut,
          width: resolvedSize,
          height: resolvedSize,
          decoration: BoxDecoration(
            gradient: gradient,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(highlighted ? 0.55 : 0.35),
                blurRadius: highlighted ? 26 : 14,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(glowOpacity),
                blurRadius: glowBlur,
                spreadRadius: glowSpread,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              imageWidget,
              const ClipOval(child: GlossyOverlay()),
              if (_isCompleted(state))
                Positioned(
                  bottom: 6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      3,
                      (index) => Icon(
                        index < _starsForState(state)
                            ? Icons.star
                            : Icons.star_border,
                        size: 12,
                        color: Colors.amberAccent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  double _responsiveSize(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 360) return 44;
    if (width < 420) return 52;
    if (width < 600) return 60;
    return 68;
  }

  bool _isCompleted(StationNodeState state) {
    return state == StationNodeState.completed1 ||
        state == StationNodeState.completed2 ||
        state == StationNodeState.completed3;
  }

  int _starsForState(StationNodeState state) {
    switch (state) {
      case StationNodeState.completed1:
        return 1;
      case StationNodeState.completed2:
        return 2;
      case StationNodeState.completed3:
        return 3;
      default:
        return 0;
    }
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

  static const List<double> _grayscaleMatrix = [
    0.33,
    0.33,
    0.33,
    0,
    0,
    0.33,
    0.33,
    0.33,
    0,
    0,
    0.33,
    0.33,
    0.33,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  static const Map<StationNodeState, String> _nodeAssets = {
    StationNodeState.unlocked: 'assets/map_nodes/station_unlocked.png',
    StationNodeState.locked: 'assets/map_nodes/station_locked.png',
    StationNodeState.completed1: 'assets/map_nodes/station_completed_1.png',
    StationNodeState.completed2: 'assets/map_nodes/station_completed_2.png',
    StationNodeState.completed3: 'assets/map_nodes/station_completed_3.png',
  };
}
