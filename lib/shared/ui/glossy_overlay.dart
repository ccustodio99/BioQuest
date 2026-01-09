import 'package:flutter/material.dart';

class GlossyOverlay extends StatelessWidget {
  const GlossyOverlay({
    super.key,
    this.widthFactor = 0.8,
    this.heightFactor = 0.55,
  });

  final double widthFactor;
  final double heightFactor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        heightFactor: heightFactor,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.6),
                Colors.white.withOpacity(0.0),
              ],
              stops: const [0.0, 0.9],
            ),
          ),
        ),
      ),
    );
  }
}
