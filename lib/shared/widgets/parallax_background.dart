import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A single layer rendered inside [ParallaxBackground].
class ParallaxLayer {
  const ParallaxLayer({
    required this.child,
    this.parallaxRatio = 0.08,
    this.driftRatio = 0.0,
    this.idleAmplitude = 0.0,
    this.idlePhase = 0.0,
    this.baseOffset = Offset.zero,
    this.alignment = Alignment.center,
    this.overscanFactor = 1.2,
  });

  /// Widget displayed for this layer.
  final Widget child;

  /// Multiplier used to translate the layer during scrolling (higher = faster).
  final double parallaxRatio;

  /// Multiplier used to translate the layer during camera drift (higher = faster).
  final double driftRatio;

  /// Idle bobbing amplitude in logical pixels.
  final double idleAmplitude;

  /// Phase offset for the idle bobbing motion.
  final double idlePhase;

  /// Static offset applied before parallax translation.
  final Offset baseOffset;

  /// Alignment used when placing the layer inside the stack.
  final AlignmentGeometry alignment;

  /// Multiplier that extends the layer size beyond the viewport to hide edges.
  final double overscanFactor;
}

/// Wraps content with layered visuals that shift based on scroll, drift, or idle motion.
class ParallaxBackground extends StatefulWidget {
  const ParallaxBackground({
    super.key,
    required this.layers,
    required this.child,
    this.scrollOffset,
    this.driftOffset,
    this.driftAmplitude = 16.0,
    this.enableIdleMotion = true,
    this.idleDuration = const Duration(seconds: 10),
  });

  /// Layers rendered behind [child].
  final List<ParallaxLayer> layers;

  /// The primary content shown above the parallax layers.
  final Widget child;

  /// Optional notifier used to drive scroll-based parallax.
  final ValueListenable<double>? scrollOffset;

  /// Optional notifier used to drive pointer/tilt drift (normalized -1..1).
  final ValueListenable<Offset>? driftOffset;

  /// Pixel amplitude applied to [driftOffset] before multiplying per layer.
  final double driftAmplitude;

  /// When true, runs a subtle idle animation when no scroll input is available.
  final bool enableIdleMotion;

  /// Duration of the idle animation loop.
  final Duration idleDuration;

  @override
  State<ParallaxBackground> createState() => _ParallaxBackgroundState();
}

class _ParallaxBackgroundState extends State<ParallaxBackground>
    with SingleTickerProviderStateMixin {
  AnimationController? _idleController;
  late Animation<double> _idleAnimation;

  @override
  void initState() {
    super.initState();
    _idleAnimation = const AlwaysStoppedAnimation<double>(0);
    _refreshIdleController();
  }

  @override
  void didUpdateWidget(covariant ParallaxBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.idleDuration != oldWidget.idleDuration ||
        widget.enableIdleMotion != oldWidget.enableIdleMotion) {
      _refreshIdleController();
    }
  }

  @override
  void dispose() {
    _idleController?.dispose();
    super.dispose();
  }

  void _refreshIdleController() {
    final shouldAnimate = widget.enableIdleMotion && !_isTestEnvironment();
    if (!shouldAnimate) {
      _idleController?.dispose();
      _idleController = null;
      _idleAnimation = const AlwaysStoppedAnimation<double>(0);
      return;
    }

    if (_idleController == null) {
      _idleController = AnimationController(
        vsync: this,
        duration: widget.idleDuration,
      )..repeat();
      _idleAnimation = Tween<double>(begin: 0, end: math.pi * 2).animate(
        CurvedAnimation(parent: _idleController!, curve: Curves.easeInOut),
      );
      return;
    }

    if (_idleController!.duration != widget.idleDuration) {
      _idleController!..duration = widget.idleDuration;
    }
  }

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[_idleAnimation];
    if (widget.scrollOffset != null) {
      listenables.add(widget.scrollOffset!);
    }
    if (widget.driftOffset != null) {
      listenables.add(widget.driftOffset!);
    }

    return AnimatedBuilder(
      animation: Listenable.merge(listenables),
      builder: (context, _) {
        final scrollOffset = widget.scrollOffset?.value ?? 0.0;
        final drift = widget.driftOffset?.value ?? Offset.zero;
        final idleAngle = _idleAnimation.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            ..._buildLayers(scrollOffset, drift, idleAngle),
            widget.child,
          ],
        );
      },
    );
  }

  List<Widget> _buildLayers(
    double scrollOffset,
    Offset drift,
    double idleAngle,
  ) {
    final driftPixels = Offset(
      drift.dx * widget.driftAmplitude,
      drift.dy * widget.driftAmplitude,
    );

    return widget.layers
        .map((layer) {
          final yShift = scrollOffset * layer.parallaxRatio;
          final idleShift = layer.idleAmplitude == 0.0
              ? 0.0
              : math.sin(idleAngle + layer.idlePhase) * layer.idleAmplitude;
          final driftShift = Offset(
            driftPixels.dx * layer.driftRatio,
            driftPixels.dy * layer.driftRatio,
          );

          return Positioned.fill(
            child: Transform.translate(
              offset:
                  layer.baseOffset +
                  Offset(driftShift.dx, driftShift.dy + yShift + idleShift),
              child: Align(
                alignment: layer.alignment,
                child: FractionallySizedBox(
                  widthFactor: layer.overscanFactor,
                  heightFactor: layer.overscanFactor,
                  child: layer.child,
                ),
              ),
            ),
          );
        })
        .toList(growable: false);
  }

  bool _isTestEnvironment() {
    if (!kDebugMode) {
      return false;
    }
    final testFlag = const String.fromEnvironment(
      'FLUTTER_TEST',
      defaultValue: '',
    );
    if (testFlag == 'true') {
      return true;
    }
    final bindingType = WidgetsBinding.instance.runtimeType.toString();
    return bindingType.contains('Test');
  }
}

/// Default layered background used by quiz, results, and station preview screens.
List<ParallaxLayer> ambientParallaxLayers() {
  return const [
    ParallaxLayer(
      parallaxRatio: 0.018,
      driftRatio: 0.10,
      idleAmplitude: 10,
      overscanFactor: 1.2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D2036), Color(0xFF0F2A44)],
          ),
        ),
      ),
    ),
    ParallaxLayer(
      parallaxRatio: 0.032,
      driftRatio: 0.16,
      idleAmplitude: 14,
      overscanFactor: 1.25,
      baseOffset: Offset(0, -24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.2, -0.45),
            radius: 1.15,
            colors: [Color(0x334CC9FF), Colors.transparent],
          ),
        ),
      ),
    ),
    ParallaxLayer(
      parallaxRatio: 0.05,
      driftRatio: 0.22,
      idleAmplitude: 18,
      overscanFactor: 1.3,
      baseOffset: Offset(0, 32),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0x33000000), Colors.transparent],
          ),
        ),
      ),
    ),
  ];
}
