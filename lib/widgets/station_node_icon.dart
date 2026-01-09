import 'package:flutter/material.dart';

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
    final label = _stateLabel(state);
    final assetPath = _assetForState(state);

    final resolvedSize = size ?? _responsiveSize(context);

    return Semantics(
      label: label,
      image: true,
      child: SizedBox(
        width: resolvedSize,
        height: resolvedSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:
                    (highlighted
                            ? Theme.of(context).colorScheme.primary
                            : Colors.black)
                        .withOpacity(highlighted ? 0.35 : 0.2),
                blurRadius: highlighted ? 12 : 6,
                offset: const Offset(0, 4),
              ),
            ],
            border: highlighted
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  )
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Image.asset(assetPath, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  double _responsiveSize(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 360) return 40;
    if (width < 420) return 48;
    if (width < 600) return 56;
    return 64;
  }

  String _assetForState(StationNodeState state) {
    switch (state) {
      case StationNodeState.unlocked:
        return 'assets/map_nodes/station_unlocked.png';
      case StationNodeState.locked:
        return 'assets/map_nodes/station_locked.png';
      case StationNodeState.completed1:
        return 'assets/map_nodes/station_completed_1.png';
      case StationNodeState.completed2:
        return 'assets/map_nodes/station_completed_2.png';
      case StationNodeState.completed3:
        return 'assets/map_nodes/station_completed_3.png';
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
