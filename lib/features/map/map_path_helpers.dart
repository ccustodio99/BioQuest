import 'dart:math' as math;

/// Computes a subtle horizontal offset that sweeps the path from right to left
/// while keeping every station node inside the viewport.
double calculateHorizontalTurnOffset({
  required double width,
  required double progress,
}) {
  if (width <= 0) {
    return 0.0;
  }

  final clampedProgress = progress.clamp(0.0, 1.0);
  const amplitudeFraction = 0.15;
  const turnCycleCount = 2.65;
  const phaseShift = math.pi / 6;
  final amplitude = width * amplitudeFraction;
  final direction = math.sin(
    clampedProgress * math.pi * turnCycleCount + phaseShift,
  );
  final edgeFocus = 1.0 - ((clampedProgress - 0.5).abs() * 2.0).clamp(0.0, 1.0);
  final influence = 0.32 + 0.53 * edgeFocus;
  return direction * amplitude * influence;
}
