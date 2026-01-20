import 'dart:math' as math;
import 'dart:ui' show MaskFilter, PathMetric, Rect;

import 'package:flutter/material.dart';

class NeonDashedPathPainter extends CustomPainter {
  NeonDashedPathPainter({
    required this.points,
    required this.animation,
    this.gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFF8BD3),
        Color(0xFF9F82FF),
        Color(0xFF6BD9FF),
        Color(0xFF7CF3D8),
      ],
    ),
    this.strokeWidth = 12,
    this.dashLength = 24,
    this.dashGap = 14,
  }) : super(repaint: animation) {
    _path = _buildSmoothPath(points);
    _metrics = points.length < 2
        ? const []
        : _path.computeMetrics().toList(growable: false);
    _totalLength = _metrics.fold<double>(
      0.0,
      (sum, metric) => sum + metric.length,
    );
  }

  final List<Offset> points;
  final Animation<double> animation;
  final Gradient gradient;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;

  late final Path _path;
  late final List<PathMetric> _metrics;
  late final double _totalLength;

  @override
  void paint(Canvas canvas, Size size) {
    if (_metrics.isEmpty || _totalLength <= 0) {
      return;
    }

    final shaderBounds = Rect.fromLTWH(0, 0, size.width, size.height);
    final dashCycle = dashLength + dashGap;
    final dashOffset = animation.value * dashCycle;

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = strokeWidth * 1.65
      ..shader = gradient.createShader(shaderBounds)
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(0.55),
        BlendMode.modulate,
      )
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, strokeWidth * 1.2);

    final mainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = strokeWidth
      ..shader = gradient.createShader(shaderBounds)
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(0.9),
        BlendMode.modulate,
      );

    _drawDashes(canvas, glowPaint, dashOffset);
    _drawDashes(canvas, mainPaint, dashOffset);
  }

  void _drawDashes(Canvas canvas, Paint paint, double dashOffset) {
    if (_metrics.isEmpty || _totalLength <= 0) {
      return;
    }
    final step = dashLength + dashGap;

    for (final metric in _metrics) {
      for (
        double distance = -dashOffset;
        distance < metric.length;
        distance += step
      ) {
        final start = math.max(0.0, distance);
        final end = math.min(distance + dashLength, metric.length);
        if (end <= 0 || end <= start) {
          continue;
        }
        canvas.drawPath(metric.extractPath(start, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant NeonDashedPathPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.dashGap != dashGap ||
        oldDelegate.animation != animation;
  }
}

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
