import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class WorldGradientOverlayComponent extends PositionComponent {
  WorldGradientOverlayComponent({required this.gradient, super.priority})
    : super(anchor: Anchor.topLeft);

  final Gradient gradient;

  @override
  void render(Canvas canvas) {
    if (size.x <= 0 || size.y <= 0) {
      return;
    }
    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);
  }
}
