import 'package:flutter/material.dart';

/// Shared visual tokens used by map-related screens.
const LinearGradient worldMapBackgroundGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0xFF120A2B),
    Color(0xFF1B1340),
    Color(0xFF1D2D55),
    Color(0xFF150A2E),
    Color(0xFF0B081C),
  ],
  stops: [0.0, 0.3, 0.55, 0.78, 1.0],
);
