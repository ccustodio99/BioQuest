import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/shared/theme/app_theme.dart';

class StationInfoComponent extends PositionComponent with TapCallbacks {
  StationInfoComponent({
    required this.station,
    required this.onInfoTap,
    required this.reduceMotion,
  }) : super(size: Vector2.all(28), anchor: Anchor.center);

  final Station station;
  final VoidCallback onInfoTap;
  final bool reduceMotion;

  static final _textStyle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );
  final TextPainter _textPainter = TextPainter(
    text: TextSpan(text: 'i', style: _textStyle),
    textDirection: TextDirection.ltr,
  );

  @override
  void onLoad() {
    super.onLoad();
    _textPainter.layout();
  }

  @override
  void render(Canvas canvas) {
    final radius = size.x / 2;
    final backPaint = Paint()
      ..shader = AppTheme.stationCardGradient.createShader(
        Rect.fromCircle(center: Offset(radius, radius), radius: radius),
      );
    canvas.drawCircle(Offset(radius, radius), radius, backPaint);
    final innerPaint = Paint()..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(Offset(radius, radius), radius * 0.82, innerPaint);
    final textOffset = Offset(
      radius - _textPainter.width / 2,
      radius - _textPainter.height / 2,
    );
    _textPainter.paint(canvas, textOffset);
  }

  @override
  void onTapUp(TapUpEvent event) {
    onInfoTap();
    if (reduceMotion) {
      return;
    }
    add(
      ScaleEffect.to(
        Vector2.all(0.85),
        EffectController(
          duration: 0.08,
          reverseDuration: 0.08,
          curve: Curves.easeOut,
        ),
      ),
    );
  }
}
