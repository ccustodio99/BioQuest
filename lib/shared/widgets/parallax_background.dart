import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

/// A single layer rendered inside [ParallaxBackground].
class ParallaxLayer {
  const ParallaxLayer({
    required this.child,
    this.parallaxRatio = 0.08,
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

/// Wraps content with layered visuals that shift based on scroll or idle motion.
class ParallaxBackground extends StatefulWidget {
  const ParallaxBackground({
    super.key,
    required this.layers,
    required this.child,
    this.scrollOffset,
    this.enableIdleMotion = true,
    this.idleDuration = const Duration(seconds: 10),
  });

  /// Layers rendered behind [child].
  final List<ParallaxLayer> layers;

  /// The primary content shown above the parallax layers.
  final Widget child;

  /// Optional notifier used to drive scroll-based parallax.
  final ValueListenable<double>? scrollOffset;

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
    final animation = _idleAnimation;

    if (widget.scrollOffset != null) {
      return ValueListenableBuilder<double>(
        valueListenable: widget.scrollOffset!,
        builder: (context, offset, _) {
          return AnimatedBuilder(
            animation: animation,
            builder: (context, __) {
              return _buildLayers(offset, animation.value);
            },
          );
        },
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return _buildLayers(0, animation.value);
      },
    );
  }

  Widget _buildLayers(double offset, double idlePhase) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        for (final layer in widget.layers)
          Positioned.fill(
            child: IgnorePointer(
              child: Transform.translate(
                offset: Offset(
                  layer.baseOffset.dx,
                  layer.baseOffset.dy +
                      _verticalShift(layer, offset, idlePhase),
                ),
                child: Align(
                  alignment: layer.alignment,
                  child: _buildLayerChild(layer),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }

  double _verticalShift(ParallaxLayer layer, double offset, double idlePhase) {
    final scrollShift = -offset * layer.parallaxRatio;
    final idleShift = layer.idleAmplitude > 0
        ? math.sin(idlePhase + layer.idlePhase) * layer.idleAmplitude
        : 0.0;
    return scrollShift + idleShift;
  }

  bool _isTestEnvironment() {
    var isTest = false;
    assert(() {
      isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
      return true;
    }());
    return isTest;
  }

  Widget _buildLayerChild(ParallaxLayer layer) {
    final overscan = math.max(layer.overscanFactor, 1.0);
    if (overscan <= 1.0) {
      return SizedBox.expand(child: layer.child);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
          return SizedBox.expand(child: layer.child);
        }
        final width = constraints.maxWidth * overscan;
        final height = constraints.maxHeight * overscan;
        return SizedBox(
          width: width,
          height: height,
          child: layer.child,
        );
      },
    );
  }
}

/// Helpers for screens that want a soft ambient parallax layer set.
List<ParallaxLayer> ambientParallaxLayers({
  Color? accentColor,
  Alignment accentAlignment = const Alignment(-0.35, -0.4),
}) {
  final accent =
      accentColor ??
      (AppTheme.worldInfoGradient.colors.isNotEmpty
          ? AppTheme.worldInfoGradient.colors.first.withOpacity(0.45)
          : Colors.white.withOpacity(0.45));

  return [
    ParallaxLayer(
      parallaxRatio: 0.025,
      idleAmplitude: 12,
      alignment: accentAlignment,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: accentAlignment,
            radius: 0.8,
            colors: [accent, Colors.transparent],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    ),
    ParallaxLayer(
      parallaxRatio: 0.035,
      idleAmplitude: 8,
      idlePhase: 1.3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.candyPulseGradient.colors.last.withOpacity(0.3),
              Colors.transparent,
            ],
          ),
        ),
      ),
    ),
    ParallaxLayer(
      parallaxRatio: 0.015,
      idleAmplitude: 5,
      child: Image.asset(
        'assets/backgrounds/bio_pattern_tile.png',
        repeat: ImageRepeat.repeat,
        color: Colors.white.withOpacity(0.06),
        colorBlendMode: BlendMode.screen,
        filterQuality: FilterQuality.high,
      ),
    ),
    ParallaxLayer(
      parallaxRatio: 0.01,
      idleAmplitude: 4,
      child: Image.asset(
        'assets/backgrounds/background.png',
        fit: BoxFit.cover,
        color: Colors.white.withOpacity(0.12),
        colorBlendMode: BlendMode.lighten,
        filterQuality: FilterQuality.high,
      ),
    ),
  ];
}
