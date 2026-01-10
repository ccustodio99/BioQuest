import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

class MapPathPainter extends CustomPainter {
  MapPathPainter({
    required this.points,
    required this.gradient,
    this.thickness = 26,
  }) {
    _path = _buildPath(points);
    _metrics = points.length < 2
        ? const []
        : _path.computeMetrics().toList(growable: false);
  }

  final List<Offset> points;
  final Gradient gradient;
  final double thickness;
  late final Path _path;
  late final List<PathMetric> _metrics;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }

    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 1.08
      ..color = Colors.black.withValues(alpha: 0.28);

    canvas.save();
    canvas.translate(0, thickness * 0.1);
    canvas.drawPath(_path, shadowPaint);
    canvas.restore();

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness
      ..shader = gradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawPath(_path, paint);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness * 0.22
      ..color = const Color(0xFFEAF8FF).withValues(alpha: 0.22);

    canvas.save();
    canvas.translate(-thickness * 0.04, -thickness * 0.06);
    canvas.drawPath(_path, highlightPaint);
    canvas.restore();

    _drawBubbles(canvas);
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.gradient != gradient ||
        oldDelegate.thickness != thickness;
  }

  static Path _buildPath(List<Offset> points) {
    if (points.length < 2) {
      return Path();
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final current = points[index];
      final controlX = (previous.dx + current.dx) / 2;
      final controlY = (previous.dy + current.dy) / 2;

      path.quadraticBezierTo(controlX, previous.dy, controlX, controlY);
      path.quadraticBezierTo(controlX, current.dy, current.dx, current.dy);
    }
    return path;
  }

  void _drawBubbles(Canvas canvas) {
    if (_metrics.isEmpty) {
      return;
    }
    final baseSpacing = math.max(18, thickness * 1.05);
    final baseRadius = math.max(1.8, thickness * 0.1);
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
        final wobble = (math.sin(distance * 0.16) + 1) / 2;
        final radius = baseRadius + wobble * (baseRadius * 0.45);
        final alpha = 0.08 + wobble * 0.12;
        final normal = _normalFor(tangent.vector);
        final drift =
            (math.cos(distance * 0.12) * 0.5 + 0.5) * (thickness * 0.12);
        final position = tangent.position + normal * drift;

        bubblePaint.color = Colors.white.withValues(alpha: alpha);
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
