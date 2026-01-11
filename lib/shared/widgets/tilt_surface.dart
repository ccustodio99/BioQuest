import 'package:flutter/material.dart';

/// Applies a subtle 3D tilt to its [child] based on pointer interaction.
class TiltSurface extends StatefulWidget {
  const TiltSurface({
    super.key,
    required this.child,
    this.enabled = true,
    this.maxTilt = 0.055,
    this.depth = 0.0012,
  });

  final Widget child;
  final bool enabled;
  final double maxTilt;
  final double depth;

  @override
  State<TiltSurface> createState() => _TiltSurfaceState();
}

class _TiltSurfaceState extends State<TiltSurface> {
  Offset? _pointer;

  void _updatePointer(Offset? pointer) {
    if (!widget.enabled) return;
    if (_pointer == pointer) {
      return;
    }
    setState(() => _pointer = pointer);
  }

  void _handlePointer(PointerEvent event) {
    _updatePointer(event.localPosition);
  }

  Duration get _animationDuration {
    if (!widget.enabled || _isTestEnvironment()) {
      return Duration.zero;
    }
    return const Duration(milliseconds: 260);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return MouseRegion(
      onHover: _handlePointer,
      onExit: (_) => _updatePointer(null),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanDown: (details) => _updatePointer(details.localPosition),
        onPanUpdate: (details) => _updatePointer(details.localPosition),
        onPanEnd: (_) => _updatePointer(null),
        onTapCancel: () => _updatePointer(null),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final normalized = _normalizePointer(constraints.biggest);
            final tiltX = normalized.dy * widget.maxTilt;
            final tiltY = -normalized.dx * widget.maxTilt;
            final matrix = Matrix4.identity()
              ..setEntry(3, 2, widget.depth)
              ..rotateX(tiltX)
              ..rotateY(tiltY);
            return AnimatedContainer(
              duration: _animationDuration,
              curve: Curves.easeOutCubic,
              transform: matrix,
              transformAlignment: Alignment.center,
              child: widget.child,
            );
          },
        ),
      ),
    );
  }

  Offset _normalizePointer(Size size) {
    if (_pointer == null || size.width == 0 || size.height == 0) {
      return Offset.zero;
    }
    final dx = (_pointer!.dx / size.width) * 2 - 1;
    final dy = (_pointer!.dy / size.height) * 2 - 1;
    return Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
  }

  bool _isTestEnvironment() {
    var isTest = false;
    assert(() {
      isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
      return true;
    }());
    return isTest;
  }
}
