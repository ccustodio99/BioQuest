import 'package:flutter/material.dart';

class MapPathPainter extends CustomPainter {
  const MapPathPainter({
    required this.points,
    required this.gradient,
    this.thickness = 26,
  });

  final List<Offset> points;
  final Gradient gradient;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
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

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness
      ..shader = gradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.gradient != gradient ||
        oldDelegate.thickness != thickness;
  }
}
