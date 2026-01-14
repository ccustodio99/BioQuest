import 'dart:math' as math;
import 'dart:ui' show MaskFilter, PathMetric, Rect;

import 'package:flutter/material.dart';
import 'package:bioquest/features/map/map_depth_model.dart';

Path _buildSmoothPath(List<Offset> points) {
  if (points.length < 2) {
    return Path();
  }
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  const smoothing = 0.22;

  for (var index = 0; index < points.length - 1; index++) {
    final p0 = points[index == 0 ? index : index - 1];
    final p1 = points[index];
    final p2 = points[index + 1];
    final p3 = index + 2 < points.length
        ? points[index + 2]
        : points[index + 1];

    final control1 = p1 + (p2 - p0) * smoothing;
    final control2 = p2 - (p3 - p1) * smoothing;
    path.cubicTo(
      control1.dx,
      control1.dy,
      control2.dx,
      control2.dy,
      p2.dx,
      p2.dy,
    );
  }

  return path;
}

double _clamp01(double value) => value < 0
    ? 0
    : value > 1
    ? 1
    : value;

double _lerp(double start, double end, double t) =>
    start + (end - start) * _clamp01(t);

class MapPathPainter extends CustomPainter {
  MapPathPainter({
    required this.points,
    required this.gradient,
    required this.progressGradient,
    required this.lightDirection,
    required this.depthModel,
    required this.atmosphereConfig,
    required this.progress,
    this.yOffset = 0.0,
    Animation<double>? animation,
  }) : animation = animation ?? const AlwaysStoppedAnimation(0.0),
       super(repaint: animation ?? const AlwaysStoppedAnimation(0.0)) {
    _path = _buildSmoothPath(points);
    _metrics = points.length < 2
        ? const []
        : _path.computeMetrics().toList(growable: false);
    _segments = _buildSegments();
    _totalLength = _metrics.fold(0.0, (sum, metric) => sum + metric.length);
  }

  static const double _segmentLength = 18.0;
  static const double _ambientMinOpacity = 0.04;
  static const double _ambientMaxOpacity = 0.18;
  static const double _ambientNearBlur = 6.0;
  static const double _ambientFarBlur = 16.0;
  static const double _castMinOpacity = 0.04;
  static const double _castMaxOpacity = 0.12;
  static const double _castNearBlur = 10.0;
  static const double _castFarBlur = 24.0;
  static const double _castNearOffset = 0.28;
  static const double _castFarOffset = 0.42;

  final List<Offset> points;
  final Gradient gradient;
  final Gradient progressGradient;
  final Offset lightDirection;
  final MapDepthModel depthModel;
  final MapAtmosphereConfig atmosphereConfig;
  final double progress;
  final double yOffset;
  final Animation<double> animation;
  late final Path _path;
  late final List<PathMetric> _metrics;
  late final List<_TaperedPathSegment> _segments;
  late final double _totalLength;

  @override
  void paint(Canvas canvas, Size size) {
    if (_segments.isEmpty) {
      return;
    }

    final shimmer = animation.value;
    final pulse = 0.5 + 0.5 * math.sin(shimmer * math.pi * 2);
    final averageWidth =
        _segments.fold<double>(0.0, (value, segment) => value + segment.width) /
        _segments.length;
    final shaderBounds = Rect.fromLTWH(0, 0, size.width, size.height);

    _drawAmbientOcclusion(canvas);
    _drawCastShadow(canvas);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFE7FBFF).withValues(alpha: 0.65);
    for (final segment in _segments) {
      borderPaint.strokeWidth = segment.width * 1.12;
      canvas.drawPath(segment.path, borderPaint);
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(shaderBounds);
    for (final segment in _segments) {
      paint.strokeWidth = segment.width;
      canvas.drawPath(segment.path, paint);
    }
    _drawProgressStroke(canvas, shaderBounds);

    final innerGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFF6FFFB).withValues(alpha: 0.35 + 0.1 * pulse);
    for (final segment in _segments) {
      innerGlowPaint.strokeWidth = segment.width * 0.6;
      canvas.drawPath(segment.path, innerGlowPaint);
    }

    _drawCandyStripes(canvas, shimmer);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFEAF8FF).withValues(alpha: 0.28 + 0.12 * pulse);
    final highlightOffset = Offset(
      -lightDirection.dx * averageWidth * 0.12,
      -lightDirection.dy * averageWidth * 0.12,
    );
    canvas.save();
    canvas.translate(highlightOffset.dx, highlightOffset.dy);
    for (final segment in _segments) {
      highlightPaint.strokeWidth = segment.width * 0.2;
      canvas.drawPath(segment.path, highlightPaint);
    }
    canvas.restore();

    _drawSprinkles(canvas, shimmer);
    _applyPathVisibility(canvas);
  }

  void _drawAmbientOcclusion(Canvas canvas) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final segment in _segments) {
      final depth = segment.depthT;
      paint.strokeWidth = segment.width * 0.96;
      paint.color = Colors.black.withOpacity(
        _lerp(_ambientMinOpacity, _ambientMaxOpacity, depth),
      );
      paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        _lerp(_ambientFarBlur, _ambientNearBlur, depth),
      );
      canvas.drawPath(segment.path, paint);
    }
    paint.maskFilter = null;
  }

  void _drawCastShadow(Canvas canvas) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final segment in _segments) {
      final depth = segment.depthT;
      paint.strokeWidth = segment.width * 0.94;
      paint.color = Colors.black.withOpacity(
        _lerp(_castMinOpacity, _castMaxOpacity, depth),
      );
      paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        _lerp(_castFarBlur, _castNearBlur, depth),
      );
      final offsetFactor = _lerp(_castFarOffset, _castNearOffset, depth);
      final offset = lightDirection * (segment.width * offsetFactor);
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.drawPath(segment.path, paint);
      canvas.restore();
    }
    paint.maskFilter = null;
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.gradient != gradient ||
        oldDelegate.progressGradient != progressGradient ||
        oldDelegate.progress != progress ||
        oldDelegate.animation != animation ||
        oldDelegate.lightDirection != lightDirection ||
        oldDelegate.yOffset != yOffset ||
        !_depthModelEquals(oldDelegate.depthModel, depthModel);
  }

  bool _depthModelEquals(MapDepthModel a, MapDepthModel b) {
    return a.contentHeight == b.contentHeight && a.taperConfig == b.taperConfig;
  }

  void _drawProgressStroke(Canvas canvas, Rect shaderBounds) {
    if (_metrics.isEmpty || _totalLength <= 0) {
      return;
    }
    final normalizedProgress = progress.clamp(0.0, 1.0);
    if (normalizedProgress <= 0) {
      return;
    }

    var remaining = normalizedProgress * _totalLength;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = progressGradient.createShader(shaderBounds);

    for (final metric in _metrics) {
      if (remaining <= 0) {
        break;
      }
      final length = math.min(metric.length, remaining);
      if (length <= 0) {
        break;
      }
      final segmentPath = metric.extractPath(0, length);
      final width = _strokeWidthAtMetric(metric, length * 0.5);
      paint.strokeWidth = width;
      canvas.drawPath(segmentPath, paint);
      remaining -= length;
    }
  }

  void _drawCandyStripes(Canvas canvas, double phase) {
    if (_metrics.isEmpty) {
      return;
    }

    final stripePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final metric in _metrics) {
      final baseWidth = _strokeWidthAtMetric(metric, metric.length * 0.5);
      final stripeLength = math.max(14, baseWidth * 0.9);
      final gap = stripeLength * 0.9;
      final step = stripeLength + gap;
      final offset = phase * step;
      var stripeIndex = 0;
      for (
        double distance = -stripeLength + offset;
        distance < metric.length;
        distance += step
      ) {
        final start = distance.clamp(0.0, metric.length);
        final end = (distance + stripeLength).clamp(0.0, metric.length);
        if (end - start < 1) {
          stripeIndex += 1;
          continue;
        }
        final stripePath = metric.extractPath(start, end);
        final wave = math.sin(phase * math.pi * 2 + distance * 0.05);
        final alpha = 0.42 + 0.1 * wave;
        stripePaint.color =
            (stripeIndex.isEven
                    ? const Color(0xFFFDF5FF)
                    : const Color(0xFFE8FFF8))
                .withValues(alpha: alpha);
        final stripeMid = (start + end) * 0.5;
        final stripeWidth = _strokeWidthAtMetric(metric, stripeMid);
        stripePaint.strokeWidth = stripeWidth * 0.42;
        canvas.drawPath(stripePath, stripePaint);
        stripeIndex += 1;
      }
    }
  }

  void _drawSprinkles(Canvas canvas, double phase) {
    if (_metrics.isEmpty) {
      return;
    }
    final bubblePaint = Paint()..style = PaintingStyle.fill;

    for (final metric in _metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final tangent = metric.getTangentForOffset(distance);
        if (tangent == null) {
          distance += 4;
          continue;
        }
        final width = _strokeWidthAtMetric(metric, distance);
        final baseSpacing = math.max(20, width * 1.05);
        final baseRadius = math.max(2.0, width * 0.12);
        final wobble = math.sin(distance * 0.18 + phase * math.pi * 2);
        final radius = baseRadius + ((wobble + 1) / 2) * (baseRadius * 0.5);
        final alpha = 0.08 + ((wobble + 1) / 2) * 0.16;
        final normal = _normalFor(tangent.vector);
        final drift =
            (math.cos(distance * 0.12 + phase * math.pi * 2) * 0.5 + 0.5) *
            (width * 0.16);
        final position = tangent.position + normal * drift;

        final color = Color.lerp(
          const Color(0xFFFFFFFF),
          const Color(0xFFD9F6FF),
          (wobble + 1) / 2,
        );
        bubblePaint.color = (color ?? Colors.white).withValues(alpha: alpha);
        canvas.drawCircle(position, radius, bubblePaint);
        distance += math.max(baseSpacing, 4);
      }
    }
  }

  double _strokeWidthAtMetric(PathMetric metric, double distance) {
    final tangent = metric.getTangentForOffset(
      distance.clamp(0.0, metric.length),
    );
    if (tangent == null) {
      return depthModel.pathWidthForY(yOffset);
    }
    return depthModel.pathWidthForY(tangent.position.dy + yOffset);
  }

  List<_TaperedPathSegment> _buildSegments() {
    if (_metrics.isEmpty) {
      return [];
    }
    final segments = <_TaperedPathSegment>[];
    for (final metric in _metrics) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + _segmentLength, metric.length);
        if (end - distance < 0.5) {
          break;
        }
        final segmentPath = metric.extractPath(distance, end);
        final mid = (distance + end) * 0.5;
        final tangent = metric.getTangentForOffset(mid);
        if (tangent == null) {
          distance = end;
          continue;
        }
        final globalY = tangent.position.dy + yOffset;
        final width = depthModel.pathWidthForY(globalY);
        final depthT = depthModel.normalizedDepth(globalY);
        segments.add(
          _TaperedPathSegment(path: segmentPath, width: width, depthT: depthT),
        );
        distance = end;
      }
    }
    return segments;
  }

  void _applyPathVisibility(Canvas canvas) {
    final minOpacity = atmosphereConfig.minPathOpacity.clamp(0.0, 1.0);
    if (minOpacity <= 0 || _segments.isEmpty) {
      return;
    }
    final visibilityPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.screen
      ..color = Colors.white.withValues(alpha: minOpacity);
    for (final segment in _segments) {
      visibilityPaint.strokeWidth = segment.width;
      canvas.drawPath(segment.path, visibilityPaint);
    }
  }

  static Offset _normalFor(Offset vector) {
    final length = vector.distance;
    if (length == 0) {
      return Offset.zero;
    }
    return Offset(-vector.dy / length, vector.dx / length);
  }
}

class _TaperedPathSegment {
  const _TaperedPathSegment({
    required this.path,
    required this.width,
    required this.depthT,
  });

  final Path path;
  final double width;
  final double depthT;
}

class MapDepthPainter extends CustomPainter {
  MapDepthPainter({
    required this.points,
    required this.thickness,
    required this.lightDirection,
    required this.styleConfig,
  }) {
    _path = _buildSmoothPath(points);
  }

  final List<Offset> points;
  final double thickness;
  final Offset lightDirection;
  final MapDepthStyleConfig styleConfig;
  late final Path _path;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }

    final bounds = Offset.zero & size;
    final corridorPath = Path()..addPath(_path, Offset.zero);
    final corridorStrokeWidth = thickness * 4.2;
    const corridorBlurSigma = 14.0;
    final corridorBounds = corridorPath.getBounds().inflate(
      corridorStrokeWidth * 0.6,
    );
    final depthGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withOpacity(0.035),
        Colors.transparent,
        styleConfig.hazeColor.withOpacity(0.07),
      ],
      stops: const [0.0, 0.35, 1.0],
    );

    final hazeColors = [
      styleConfig.hazeColor.withOpacity(styleConfig.hazeTopOpacity * 0.7),
      styleConfig.hazeColor.withOpacity(
        (styleConfig.hazeTopOpacity + styleConfig.hazeBottomOpacity) * 0.35,
      ),
      styleConfig.hazeColor.withOpacity(styleConfig.hazeBottomOpacity * 0.8),
    ];

    final centroid = _centroid(points);
    final alignedCentroid = Alignment(
      size.width == 0 ? 0 : (centroid.dx / size.width) * 2 - 1,
      size.height == 0 ? 0 : (centroid.dy / size.height) * 2 - 1,
    );

    canvas.saveLayer(corridorBounds, Paint());
    canvas.clipRect(corridorBounds);
    canvas.clipPath(corridorPath);
    canvas.drawRect(
      corridorBounds,
      Paint()
        ..shader = depthGradient.createShader(corridorBounds)
        ..blendMode = BlendMode.screen,
    );
    canvas.drawRect(
      corridorBounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: hazeColors,
          stops: styleConfig.hazeStops,
        ).createShader(corridorBounds)
        ..blendMode = BlendMode.screen,
    );
    canvas.drawRect(
      corridorBounds,
      Paint()
        ..shader = RadialGradient(
          center: alignedCentroid,
          radius: 0.65,
          colors: [Colors.white.withValues(alpha: 0.18), Colors.transparent],
        ).createShader(corridorBounds),
    );
    canvas.restore();

    final maskPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = corridorStrokeWidth
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, corridorBlurSigma)
      ..blendMode = BlendMode.dstIn
      ..color = Colors.white;
    canvas.drawPath(corridorPath, maskPaint);
    maskPaint
      ..strokeWidth = corridorStrokeWidth * 0.7
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        corridorBlurSigma * 0.6,
      );
    canvas.drawPath(corridorPath, maskPaint);

    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 1.08
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    final depthShadow = Offset(
      lightDirection.dx * thickness * 0.7,
      lightDirection.dy * thickness * 0.7,
    );
    canvas.save();
    canvas.translate(depthShadow.dx, depthShadow.dy);
    canvas.drawPath(_path, shadowPaint);
    canvas.restore();

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 0.35
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.88),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(bounds);
    final depthHighlight = Offset(
      -lightDirection.dx * thickness * 0.25,
      -lightDirection.dy * thickness * 0.25,
    );
    canvas.save();
    canvas.translate(depthHighlight.dx, depthHighlight.dy);
    canvas.drawPath(_path, highlightPaint);
    canvas.restore();
  }

  Offset _centroid(List<Offset> points) {
    if (points.isEmpty) {
      return Offset.zero;
    }
    final dx = points.fold(0.0, (sum, point) => sum + point.dx) / points.length;
    final dy = points.fold(0.0, (sum, point) => sum + point.dy) / points.length;
    return Offset(dx, dy);
  }

  @override
  bool shouldRepaint(covariant MapDepthPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.thickness != thickness ||
        oldDelegate.lightDirection != lightDirection;
  }
}
