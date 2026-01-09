import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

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

    return Semantics(
      label: _stateLabel(state),
      image: true,
      child: Container(
        width: resolvedSize,
        height: resolvedSize,
        decoration: BoxDecoration(
          gradient: gradient,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(highlighted ? 0.55 : 0.35),
              blurRadius: highlighted ? 24 : 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              _iconForState(state),
              size: resolvedSize * 0.55,
              color: Colors.white,
            ),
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
            if (highlighted)
              Positioned(
                top: 8,
                right: 10,
                child: Container(
                  width: resolvedSize * 0.2,
                  height: resolvedSize * 0.2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
          ],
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

  IconData _iconForState(StationNodeState state) {
    switch (state) {
      case StationNodeState.unlocked:
        return Icons.auto_awesome;
      case StationNodeState.locked:
        return Icons.lock;
      case StationNodeState.completed1:
      case StationNodeState.completed2:
      case StationNodeState.completed3:
        return Icons.auto_awesome;
    }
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
}
