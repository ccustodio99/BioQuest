import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'package:bioquest/shared/theme/app_theme.dart';

class MapPathComponent extends PositionComponent {
  MapPathComponent({
    required List<Vector2> points,
    required double thickness,
    Gradient? gradient,
  }) : _points = points,
       _thickness = thickness,
       _gradient = gradient ?? AppTheme.candyPulseGradient,
       super(anchor: Anchor.topLeft);

  List<Vector2> _points;
  double _thickness;
  final Gradient _gradient;
  Path _path = Path();
  Rect _shaderRect = Rect.zero;

  void updatePath({
    required List<Vector2> points,
    required double thickness,
    required Vector2 size,
  }) {
    _points = points;
    _thickness = thickness;
    this.size = size;
    _shaderRect = Rect.fromLTWH(0, 0, size.x, size.y);
    _path = _buildPath(points);
  }

  @override
  void render(Canvas canvas) {
    if (_points.length < 2) {
      return;
    }

    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _thickness * 1.18
      ..color = Colors.black.withValues(alpha: 0.28);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _thickness * 1.06
      ..color = const Color(0xFFE7FBFF).withValues(alpha: 0.6);

    final mainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _thickness
      ..shader = _gradient.createShader(_shaderRect);

    canvas.save();
    canvas.translate(0, _thickness * 0.08);
    canvas.drawPath(_path, shadowPaint);
    canvas.restore();

    canvas.drawPath(_path, borderPaint);
    canvas.drawPath(_path, mainPaint);
  }

  Path _buildPath(List<Vector2> points) {
    if (points.length < 2) {
      return Path();
    }

    final path = Path()..moveTo(points.first.x, points.first.y);
    const smoothing = 0.22;

    for (var index = 0; index < points.length - 1; index++) {
      final p0 = points[index == 0 ? index : index - 1];
      final p1 = points[index];
      final p2 = points[index + 1];
      final p3 = points[index + 2 < points.length ? index + 2 : index + 1];

      final control1 = p1 + (p2 - p0) * smoothing;
      final control2 = p2 - (p3 - p1) * smoothing;
      path.cubicTo(control1.x, control1.y, control2.x, control2.y, p2.x, p2.y);
    }

    return path;
  }
}
