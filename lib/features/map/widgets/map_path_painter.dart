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
    _metricStarts = _buildMetricStarts(_metrics);
    _totalLength = _metrics.isEmpty
        ? 0.0
        : _metricStarts.last + _metrics.last.length;
    var widthSum = 0.0;
    for (final metric in _metrics) {
      widthSum += _strokeWidthAtMetric(metric, metric.length * 0.5);
    }
    _averageWidth = _metrics.isEmpty
        ? depthModel.pathWidthForY(yOffset)
        : widthSum / _metrics.length;
  }

  static const double _minDashLength = 10.0;
  static const double _minDashGap = 6.0;
  static const double _baseGlowOpacity = 0.35;
  static const double _baseGlowBlurFactor = 0.9;
  static const double _progressGlowOpacity = 0.55;
  static const double _progressGlowBlurFactor = 1.1;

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
  late final List<double> _metricStarts;
  late final double _totalLength;
  late final double _averageWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (_metrics.isEmpty || _totalLength <= 0) {
      return;
    }

    final shaderBounds = Rect.fromLTWH(0, 0, size.width, size.height);
    final dashLength = math.max(_minDashLength, _averageWidth * 0.9);
    final dashGap = math.max(_minDashGap, _averageWidth * 0.65);
    final dashStep = dashLength + dashGap;
    final dashOffset = animation.value * dashStep;
    final progressValue = progress.clamp(0.0, 1.0);
    final baseOpacity = (atmosphereConfig.minPathOpacity * 0.9).clamp(
      0.2,
      0.75,
    );

    final baseGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = gradient.createShader(shaderBounds)
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(_baseGlowOpacity),
        BlendMode.modulate,
      )
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        _averageWidth * _baseGlowBlurFactor,
      );

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = gradient.createShader(shaderBounds)
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(baseOpacity),
        BlendMode.modulate,
      );

    final glowOffset = Offset(
      -lightDirection.dx * _averageWidth * 0.16,
      -lightDirection.dy * _averageWidth * 0.16,
    );
    canvas.save();
    canvas.translate(glowOffset.dx, glowOffset.dy);
    _drawDashedStroke(
      canvas,
      baseGlowPaint,
      dashLength: dashLength,
      dashGap: dashGap,
      dashOffset: dashOffset,
      progress: 1.0,
    );
    canvas.restore();

    _drawDashedStroke(
      canvas,
      basePaint,
      dashLength: dashLength,
      dashGap: dashGap,
      dashOffset: dashOffset,
      progress: 1.0,
    );

    if (progressValue <= 0) {
      return;
    }

    final progressGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = progressGradient.createShader(shaderBounds)
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(_progressGlowOpacity),
        BlendMode.modulate,
      )
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        _averageWidth * _progressGlowBlurFactor,
      );
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = progressGradient.createShader(shaderBounds)
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(0.95),
        BlendMode.modulate,
      );

    final progressOffset = Offset(
      -lightDirection.dx * _averageWidth * 0.2,
      -lightDirection.dy * _averageWidth * 0.2,
    );
    canvas.save();
    canvas.translate(progressOffset.dx, progressOffset.dy);
    _drawDashedStroke(
      canvas,
      progressGlowPaint,
      dashLength: dashLength,
      dashGap: dashGap,
      dashOffset: dashOffset,
      progress: progressValue,
    );
    canvas.restore();

    _drawDashedStroke(
      canvas,
      progressPaint,
      dashLength: dashLength,
      dashGap: dashGap,
      dashOffset: dashOffset,
      progress: progressValue,
    );
  }

  void _drawDashedStroke(
    Canvas canvas,
    Paint paint, {
    required double dashLength,
    required double dashGap,
    required double dashOffset,
    required double progress,
  }) {
    if (_metrics.isEmpty || _totalLength <= 0) {
      return;
    }
    final step = dashLength + dashGap;
    final progressEnd = (_totalLength * progress).clamp(0.0, _totalLength);
    if (progressEnd <= 0) {
      return;
    }

    for (var metricIndex = 0; metricIndex < _metrics.length; metricIndex++) {
      final metric = _metrics[metricIndex];
      final metricStart = _metricStarts[metricIndex];
      final metricEnd = metricStart + metric.length;
      if (metricStart >= progressEnd) {
        break;
      }

      final firstIndex = ((metricStart + dashOffset - dashLength) / step)
          .floor();
      for (var i = firstIndex; ; i += 1) {
        final dashStart = i * step - dashOffset;
        final dashEnd = dashStart + dashLength;
        if (dashStart >= metricEnd) {
          break;
        }
        if (dashEnd <= metricStart || dashEnd <= 0) {
          continue;
        }
        if (dashStart >= progressEnd) {
          break;
        }

        final clampedStart = math.max(dashStart, metricStart);
        final clampedEnd = math.min(dashEnd, metricEnd);
        final visibleStart = math.max(clampedStart, 0.0);
        final visibleEnd = math.min(clampedEnd, progressEnd);
        if (visibleEnd <= visibleStart) {
          continue;
        }
        final localStart = visibleStart - metricStart;
        final localEnd = visibleEnd - metricStart;
        if (localEnd - localStart < 0.5) {
          continue;
        }
        paint.strokeWidth = _strokeWidthAtMetric(
          metric,
          (localStart + localEnd) * 0.5,
        );
        canvas.drawPath(metric.extractPath(localStart, localEnd), paint);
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

  List<double> _buildMetricStarts(List<PathMetric> metrics) {
    final starts = <double>[];
    var cursor = 0.0;
    for (final metric in metrics) {
      starts.add(cursor);
      cursor += metric.length;
    }
    return starts;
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
