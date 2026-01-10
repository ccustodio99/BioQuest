import 'package:flutter/material.dart';

class ShakeEffect extends StatefulWidget {
  const ShakeEffect({
    super.key,
    required this.child,
    required this.shake,
    this.duration = const Duration(milliseconds: 320),
    this.offset = 6,
  });

  final Widget child;
  final bool shake;
  final Duration duration;
  final double offset;

  @override
  State<ShakeEffect> createState() => _ShakeEffectState();
}

class _ShakeEffectState extends State<ShakeEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -1.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: -0.6), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.6, end: 0.6), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.6, end: 0.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant ShakeEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.shake && widget.shake) {
      _controller
        ..stop()
        ..value = 0.0
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.shake) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_animation.value * widget.offset, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
