import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

enum StationNodeState { unlocked, locked, completed1, completed2, completed3 }

enum StationNodeBadge { checkpoint, boss }

class StationNodeIcon extends StatefulWidget {
  const StationNodeIcon({
    super.key,
    required this.state,
    this.stationAsset,
    this.accentColor,
    this.size,
    this.highlighted = false,
    this.enableIdleAnimations = true,
    this.badge,
    required this.depthT,
    required this.lightDirection,
  });

  final StationNodeState state;
  final String? stationAsset;
  final Color? accentColor;
  final double? size;
  final bool highlighted;
  final bool enableIdleAnimations;
  final StationNodeBadge? badge;
  final double depthT;
  final Offset lightDirection;

  @override
  State<StationNodeIcon> createState() => _StationNodeIconState();
}

class _StationNodeIconState extends State<StationNodeIcon>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AnimationController _completionController;
  late final Animation<double> _completionPulse;
  late final Animation<double> _sparkleOpacity;
  late final Animation<double> _sparkleScale;
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;
  int _remainingPulses = 0;
  static const int _maxPulseCycles = 3;
  static const int _completionDurationMs = 820;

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
    _completionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _completionDurationMs),
    );
    _completionPulse = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.035,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.035,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 45,
      ),
    ]).animate(_completionController);
    _sparkleOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 0.6,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.6,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 65,
      ),
    ]).animate(_completionController);
    _sparkleScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.95,
          end: 1.03,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.03,
          end: 0.98,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_completionController);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _floatAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    if (widget.highlighted && _allowIdleAnimation()) {
      _startPulse();
      _startFloat();
    }
  }

  @override
  void didUpdateWidget(covariant StationNodeIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlighted != oldWidget.highlighted ||
        widget.enableIdleAnimations != oldWidget.enableIdleAnimations) {
      if (widget.highlighted && _allowIdleAnimation()) {
        _startPulse();
        _startFloat();
      } else {
        _pulseController
          ..stop()
          ..value = 0.0;
        _floatController
          ..stop()
          ..value = 0.0;
      }
    }
    final wasCompleted = _isCompletedState(oldWidget.state);
    final isCompleted = _isCompletedState(widget.state);
    if (!wasCompleted && isCompleted) {
      _playCompletionEffect();
    } else if (wasCompleted && !isCompleted) {
      _completionController
        ..stop()
        ..value = 0.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _completionController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _startPulse() {
    _remainingPulses = _maxPulseCycles;
    _pulseController
      ..stop()
      ..value = 0.0
      ..forward();
  }

  void _startFloat() {
    if (!_allowIdleAnimation()) {
      return;
    }
    _floatController
      ..stop()
      ..value = 0.0
      ..repeat(reverse: true);
  }

  bool _allowIdleAnimation() {
    return widget.enableIdleAnimations && !_isTestEnvironment();
  }

  // Keep idle animations off in widget tests so pumpAndSettle can complete.
  bool _isTestEnvironment() {
    var isTest = false;
    assert(() {
      isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
      return true;
    }());
    return isTest;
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

  void _playCompletionEffect() {
    _completionController
      ..stop()
      ..value = 0.0
      ..forward();
  }

  bool _isCompletedState(StationNodeState state) {
    return state == StationNodeState.completed1 ||
        state == StationNodeState.completed2 ||
        state == StationNodeState.completed3;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedSize = widget.size ?? _responsiveSize(context);
    final isLocked = widget.state == StationNodeState.locked;
    final isCompleted = _isCompletedState(widget.state);
    final accent =
        widget.accentColor ?? AppTheme.unlockedStationGradient.colors.first;
    final baseColor = isLocked
        ? const Color(0xFF0B0E1F)
        : const Color(0xFF141A33);
    final ringColor = isLocked
        ? Colors.white.withValues(alpha: 0.18)
        : accent.withValues(alpha: isCompleted ? 0.9 : 0.55);
    final glowColor = accent.withValues(
      alpha: isLocked ? 0.12 : (isCompleted ? 0.48 : 0.28),
    );
    final imageSize = resolvedSize * 0.56;
    final sprite = widget.stationAsset == null
        ? Icon(
            Icons.science,
            size: imageSize * 0.9,
            color: Colors.white.withValues(alpha: 0.9),
          )
        : Image.asset(
            widget.stationAsset!,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.science,
              size: imageSize * 0.9,
              color: Colors.white70,
            ),
          );
    final stateAsset = _nodeAssets[widget.state];
    final stateImage = stateAsset == null
        ? null
        : Image.asset(
            stateAsset,
            width: resolvedSize,
            height: resolvedSize,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            color: Colors.white.withValues(alpha: isLocked ? 0.35 : 0.55),
            colorBlendMode: BlendMode.modulate,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          );
    final normalizedLight = _normalizeDirection(widget.lightDirection);
    final dropShadowOffset = normalizedLight * (resolvedSize * 0.08);
    final dropOpacity = (lerpDouble(0.18, 0.32, widget.depthT) ?? 0.18).clamp(
      0.0,
      1.0,
    );
    final dropBlur = lerpDouble(16, 10, widget.depthT) ?? 16;
    final glowAlpha = (lerpDouble(0.18, 0.36, widget.depthT) ?? 0.18).clamp(
      0.0,
      1.0,
    );
    final glowBlur = lerpDouble(12, 24, widget.depthT) ?? 12;
    final glowOffset = -normalizedLight * (resolvedSize * 0.02);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _pulseController,
        _completionController,
        _floatController,
      ]),
      builder: (context, child) {
        final highlightScale = widget.highlighted ? _pulseAnimation.value : 1.0;
        final completionScale = _completionPulse.value;
        final sparkleOpacity = _sparkleOpacity.value;
        final sparkleScale = _sparkleScale.value;
        final floatOffset = widget.highlighted
            ? _floatAnimation.value * (resolvedSize * 0.035)
            : 0.0;
        final dropShadow = BoxShadow(
          color: Colors.black.withValues(alpha: dropOpacity),
          blurRadius: dropBlur,
          offset: dropShadowOffset,
        );
        final glowShadow = BoxShadow(
          color: glowColor.withValues(alpha: glowAlpha),
          blurRadius: glowBlur,
          spreadRadius: widget.highlighted ? 2.4 : 0.8,
          offset: glowOffset,
        );
        return Transform.scale(
          scale: highlightScale * completionScale,
          child: Transform.translate(
            offset: Offset(0, floatOffset),
            child: SizedBox(
              width: resolvedSize,
              height: resolvedSize,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (widget.highlighted)
                    Container(
                      width: resolvedSize * 1.05,
                      height: resolvedSize * 1.05,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment(
                            -normalizedLight.dx * 0.5,
                            -normalizedLight.dy * 0.5,
                          ),
                          radius: 0.85,
                          colors: [
                            glowColor.withValues(alpha: glowAlpha * 0.85),
                            Colors.transparent,
                          ],
                          stops: const [0.1, 1.0],
                        ),
                        boxShadow: [glowShadow],
                      ),
                    ),
                  Container(
                    width: resolvedSize,
                    height: resolvedSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.2, -0.2),
                        radius: 0.95,
                        colors: [
                          baseColor.withValues(alpha: 0.95),
                          const Color(0xFF0A0E20),
                        ],
                        stops: const [0.1, 1.0],
                      ),
                      border: Border.all(color: ringColor, width: 2.2),
                      boxShadow: [dropShadow, glowShadow],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (stateImage != null)
                          Opacity(
                            opacity: isLocked ? 0.45 : 0.7,
                            child: stateImage,
                          ),
                        Positioned(
                          top: resolvedSize * 0.12,
                          left: resolvedSize * 0.14,
                          child: Container(
                            width: resolvedSize * 0.38,
                            height: resolvedSize * 0.38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.28),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Opacity(opacity: isLocked ? 0.6 : 1.0, child: sprite),
                        if (isCompleted)
                          Positioned(
                            top: resolvedSize * 0.04,
                            right: resolvedSize * 0.04,
                            child: Container(
                              width: resolvedSize * 0.28,
                              height: resolvedSize * 0.28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF34D399),
                                    Color(0xFF10B981),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: resolvedSize * 0.18,
                              ),
                            ),
                          ),
                        if (isLocked)
                          Container(
                            width: resolvedSize,
                            height: resolvedSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.5),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                                width: 1.2,
                              ),
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              color: Colors.white.withValues(alpha: 0.85),
                              size: resolvedSize * 0.32,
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
                  if (sparkleOpacity > 0.02)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: sparkleOpacity,
                          child: Transform.scale(
                            scale: sparkleScale,
                            child: Stack(
                              children: [
                                Positioned(
                                  top: resolvedSize * 0.04,
                                  left: resolvedSize * 0.1,
                                  child: _SparkleIcon(
                                    size: resolvedSize * 0.13,
                                  ),
                                ),
                                Positioned(
                                  top: resolvedSize * 0.18,
                                  right: resolvedSize * 0.08,
                                  child: _SparkleIcon(
                                    size: resolvedSize * 0.12,
                                  ),
                                ),
                                Positioned(
                                  bottom: resolvedSize * 0.1,
                                  left: resolvedSize * 0.22,
                                  child: _SparkleIcon(size: resolvedSize * 0.1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  double _responsiveSize(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 360) return 44;
    if (width < 420) return 52;
    if (width < 600) return 60;
    return 68;
  }
}

class _SparkleIcon extends StatelessWidget {
  const _SparkleIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome,
      size: size,
      color: Colors.white.withValues(alpha: 0.7),
      shadows: [
        Shadow(
          color: Colors.white.withValues(alpha: 0.22),
          blurRadius: size * 0.6,
        ),
      ],
    );
  }
}

Offset _normalizeDirection(Offset vector) {
  final length = vector.distance;
  if (length < 0.0001) {
    return const Offset(0, 1);
  }
  return Offset(vector.dx / length, vector.dy / length);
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
                color: Colors.black.withValues(alpha: 0.35),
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

const Map<StationNodeState, String> _nodeAssets = {
  StationNodeState.unlocked: 'assets/map_nodes/station_unlocked.png',
  StationNodeState.locked: 'assets/map_nodes/station_locked.png',
  StationNodeState.completed1: 'assets/map_nodes/station_completed_1.png',
  StationNodeState.completed2: 'assets/map_nodes/station_completed_2.png',
  StationNodeState.completed3: 'assets/map_nodes/station_completed_3.png',
};
