import 'package:flutter/material.dart';

@immutable
class NodeShadowEntry {
  const NodeShadowEntry({
    required this.center,
    required this.depthT,
    required this.nodeSize,
  });

  final Offset center;
  final double depthT;
  final double nodeSize;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NodeShadowEntry &&
        other.center == center &&
        other.depthT == depthT &&
        other.nodeSize == nodeSize;
  }

  @override
  int get hashCode => Object.hash(center, depthT, nodeSize);
}

double _clamp01(double value) => value < 0
    ? 0
    : value > 1
    ? 1
    : value;

double _lerp(double start, double end, double t) =>
    start + (end - start) * _clamp01(t);

class NodeShadowPainter extends CustomPainter {
  NodeShadowPainter({required this.shadows, required this.lightDirection})
    : _paint = Paint()..style = PaintingStyle.fill;

  static const double _aoMinOpacity = 0.05;
  static const double _aoMaxOpacity = 0.2;
  static const double _aoNearBlur = 6.0;
  static const double _aoFarBlur = 16.0;
  static const double _castMinOpacity = 0.04;
  static const double _castMaxOpacity = 0.12;
  static const double _castNearBlur = 10.0;
  static const double _castFarBlur = 24.0;
  static const double _castNearOffset = 0.28;
  static const double _castFarOffset = 0.42;

  final List<NodeShadowEntry> shadows;
  final Offset lightDirection;

  final Paint _paint;

  @override
  void paint(Canvas canvas, Size size) {
    if (shadows.isEmpty) {
      return;
    }

    for (final entry in shadows) {
      final depth = _clamp01(entry.depthT);

      // Ambient occlusion: tight, modest blur, directly under the node.
      _paint.color = Colors.black.withOpacity(
        _lerp(_aoMinOpacity, _aoMaxOpacity, depth),
      );
      _paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        _lerp(_aoFarBlur, _aoNearBlur, depth),
      );
      final aoRect = Rect.fromCenter(
        center: entry.center,
        width: entry.nodeSize * 0.82,
        height: entry.nodeSize * 0.36,
      );
      canvas.drawOval(aoRect, _paint);

      // Cast shadow: offset along the light direction, softer than AO.
      final castOpacity = _lerp(_castMinOpacity, _castMaxOpacity, depth);
      final castBlur = _lerp(_castFarBlur, _castNearBlur, depth);
      final castOffsetFactor = _lerp(_castFarOffset, _castNearOffset, depth);
      final offset = lightDirection * (entry.nodeSize * castOffsetFactor);
      _paint.color = Colors.black.withOpacity(castOpacity);
      _paint.maskFilter = MaskFilter.blur(BlurStyle.normal, castBlur);
      final castRect = Rect.fromCenter(
        center: entry.center + offset,
        width: entry.nodeSize * 0.94,
        height: entry.nodeSize * 0.44,
      );
      canvas.drawOval(castRect, _paint);
    }
    _paint.maskFilter = null;
  }

  @override
  bool shouldRepaint(covariant NodeShadowPainter oldDelegate) {
    if (oldDelegate.lightDirection != lightDirection ||
        oldDelegate.shadows.length != shadows.length) {
      return true;
    }
    for (var i = 0; i < shadows.length; i++) {
      if (oldDelegate.shadows[i] != shadows[i]) {
        return true;
      }
    }
    return false;
  }
}
