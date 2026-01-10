import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

class MapPathPainter extends CustomPainter {
  MapPathPainter({
    required this.points,
    required this.gradient,
    this.thickness = 26,
    Animation<double>? animation,
  }) : animation = animation ?? const AlwaysStoppedAnimation(0.0),
       super(repaint: animation) {
    _path = _buildPath(points);
    _metrics = points.length < 2
        ? const []
        : _path.computeMetrics().toList(growable: false);
  }

  final List<Offset> points;
  final Gradient gradient;
  final double thickness;
  final Animation<double> animation;
  late final Path _path;
  late final List<PathMetric> _metrics;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }

    final shimmer = animation.value;
    final pulse = 0.5 + 0.5 * math.sin(shimmer * math.pi * 2);

    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 1.26
      ..color = Colors.black.withValues(alpha: 0.28);

    canvas.save();
    canvas.translate(0, thickness * 0.12);
    canvas.drawPath(_path, shadowPaint);
    canvas.restore();

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 1.12
      ..color = const Color(0xFFE7FBFF).withValues(alpha: 0.65);

    canvas.drawPath(_path, borderPaint);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness
      ..shader = gradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawPath(_path, paint);

    final innerGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 0.6
      ..color = const Color(0xFFF6FFFB).withValues(alpha: 0.35 + 0.1 * pulse);

    canvas.drawPath(_path, innerGlowPaint);

    _drawCandyStripes(canvas, shimmer);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 0.2
      ..color = const Color(0xFFEAF8FF).withValues(alpha: 0.28 + 0.12 * pulse);

    canvas.save();
    canvas.translate(-thickness * 0.05, -thickness * 0.08);
    canvas.drawPath(_path, highlightPaint);
    canvas.restore();

    _drawSprinkles(canvas, shimmer);
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.gradient != gradient ||
        oldDelegate.thickness != thickness ||
        oldDelegate.animation != animation;
  }

  static Path _buildPath(List<Offset> points) {
    if (points.length < 2) {
      return Path();
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    const smoothing = 0.22;

    for (var index = 0; index < points.length - 1; index++) {
      final p0 = points[index == 0 ? index : index - 1];
      final p1 = points[index];
      final p2 = points[index + 1];
      final p3 = points[index + 2 < points.length ? index + 2 : index + 1];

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

  void _drawCandyStripes(Canvas canvas, double phase) {
    if (_metrics.isEmpty) {
      return;
    }

    final stripeLength = math.max(14, thickness * 0.9);
    final gap = stripeLength * 0.9;
    final step = stripeLength + gap;
    final offset = phase * step;
    final stripePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 0.42;

    for (final metric in _metrics) {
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
        canvas.drawPath(stripePath, stripePaint);
        stripeIndex += 1;
      }
    }
  }

  void _drawSprinkles(Canvas canvas, double phase) {
    if (_metrics.isEmpty) {
      return;
    }
    final baseSpacing = math.max(20, thickness * 1.05);
    final baseRadius = math.max(2.0, thickness * 0.12);
    final bubblePaint = Paint()..style = PaintingStyle.fill;

    for (final metric in _metrics) {
      for (
        double distance = 0;
        distance < metric.length;
        distance += baseSpacing
      ) {
        final tangent = metric.getTangentForOffset(distance);
        if (tangent == null) {
          continue;
        }
        final wobble = math.sin(distance * 0.18 + phase * math.pi * 2);
        final radius = baseRadius + ((wobble + 1) / 2) * (baseRadius * 0.5);
        final alpha = 0.08 + ((wobble + 1) / 2) * 0.16;
        final normal = _normalFor(tangent.vector);
        final drift =
            (math.cos(distance * 0.12 + phase * math.pi * 2) * 0.5 + 0.5) *
            (thickness * 0.16);
        final position = tangent.position + normal * drift;

        final color = Color.lerp(
          const Color(0xFFFFFFFF),
          const Color(0xFFD9F6FF),
          (wobble + 1) / 2,
        );
        bubblePaint.color = (color ?? Colors.white).withValues(alpha: alpha);
        canvas.drawCircle(position, radius, bubblePaint);
      }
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
