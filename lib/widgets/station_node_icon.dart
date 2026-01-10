import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/glossy_overlay.dart';

enum StationNodeState { unlocked, locked, completed1, completed2, completed3 }

enum StationNodeBadge { checkpoint, boss }

class StationNodeIcon extends StatefulWidget {
  const StationNodeIcon({
    super.key,
    required this.state,
    this.size,
    this.highlighted = false,
    this.badge,
  });

  final StationNodeState state;
  final double? size;
  final bool highlighted;
  final StationNodeBadge? badge;

  @override
  State<StationNodeIcon> createState() => _StationNodeIconState();
}

class _StationNodeIconState extends State<StationNodeIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  int _remainingPulses = 0;
  static const int _maxPulseCycles = 3;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.addStatusListener(_handlePulseStatus);
    if (widget.highlighted) {
      _startPulse();
    }
  }

  @override
  void didUpdateWidget(covariant StationNodeIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlighted != oldWidget.highlighted) {
      if (widget.highlighted) {
        _startPulse();
      } else {
        _pulseController
          ..stop()
          ..value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _startPulse() {
    _remainingPulses = _maxPulseCycles;
    _pulseController
      ..stop()
      ..value = 0.0
      ..forward();
  }

  void _handlePulseStatus(AnimationStatus status) {
    if (!widget.highlighted) {
      return;
    }
    if (status == AnimationStatus.completed) {
      _pulseController.reverse();
    } else if (status == AnimationStatus.dismissed) {
      _remainingPulses -= 1;
      if (_remainingPulses > 0) {
        _pulseController.forward();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedSize = widget.size ?? _responsiveSize(context);
    final isLocked = widget.state == StationNodeState.locked;
    final isCompleted = _isCompleted(widget.state);
    final gradient = isLocked
        ? AppTheme.lockedStationGradient
        : AppTheme.candyPulseGradient;

    final borderColor = widget.highlighted
        ? Colors.white
        : isLocked
        ? Colors.white30
        : Colors.white54;
    final assetPath = _nodeAssets[widget.state]!;
    final baseImage = Image.asset(
      assetPath,
      width: resolvedSize * 0.75,
      height: resolvedSize * 0.75,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => Icon(
        Icons.help_outline,
        size: resolvedSize * 0.45,
        color: Colors.white70,
      ),
    );

    final imageWidget = isLocked
        ? Opacity(
            opacity: 0.55,
            child: ColorFiltered(
              colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
              child: baseImage,
            ),
          )
        : baseImage;

    return Semantics(
      label: _stateLabel(widget.state),
      image: true,
      child: ScaleTransition(
        scale: widget.highlighted
            ? _pulseAnimation
            : const AlwaysStoppedAnimation(1.0),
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
                color: Colors.black.withOpacity(
                  widget.highlighted ? 0.55 : 0.35,
                ),
                blurRadius: widget.highlighted ? 26 : 14,
                offset: const Offset(0, 8),
              ),
              if (isCompleted)
                BoxShadow(
                  color: Colors.amberAccent.withOpacity(0.24),
                  blurRadius: 24,
                  spreadRadius: 1.2,
                ),
              if (widget.highlighted)
                BoxShadow(
                  color: Colors.white.withOpacity(0.32),
                  blurRadius: 28,
                  spreadRadius: 2.4,
                ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              imageWidget,
              Opacity(
                opacity: isLocked ? 0.2 : 0.4,
                child: const ClipOval(child: GlossyOverlay()),
              ),
              if (_isCompleted(widget.state))
                Positioned(
                  bottom: 6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      3,
                      (index) => Icon(
                        index < _starsForState(widget.state)
                            ? Icons.star
                            : Icons.star_border,
                        size: 12,
                        color: Colors.amberAccent,
                      ),
                    ),
                  ),
                ),
              if (widget.badge != null)
                _NodeBadge(
                  badge: widget.badge!,
                  size: resolvedSize,
                  subdued: isLocked,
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

bool _isCompleted(StationNodeState state) {
  return state == StationNodeState.completed1 ||
      state == StationNodeState.completed2 ||
      state == StationNodeState.completed3;
}

class _NodeBadge extends StatelessWidget {
  const _NodeBadge({
    required this.badge,
    required this.size,
    required this.subdued,
  });

  final StationNodeBadge badge;
  final double size;
  final bool subdued;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.3;
    final iconSize = badgeSize * 0.55;
    final gradient = badge == StationNodeBadge.boss
        ? AppTheme.worldInfoGradient
        : AppTheme.unlockedStationGradient;
    final icon = badge == StationNodeBadge.boss ? Icons.biotech : Icons.science;

    return Positioned(
      top: size * 0.08,
      right: size * 0.08,
      child: Opacity(
        opacity: subdued ? 0.65 : 1.0,
        child: Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            gradient: gradient,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white70, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: iconSize, color: Colors.white),
        ),
      ),
    );
  }
}

const List<double> _grayscaleMatrix = [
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

const Map<StationNodeState, String> _nodeAssets = {
  StationNodeState.unlocked: 'assets/map_nodes/station_unlocked.png',
  StationNodeState.locked: 'assets/map_nodes/station_locked.png',
  StationNodeState.completed1: 'assets/map_nodes/station_completed_1.png',
  StationNodeState.completed2: 'assets/map_nodes/station_completed_2.png',
  StationNodeState.completed3: 'assets/map_nodes/station_completed_3.png',
};
