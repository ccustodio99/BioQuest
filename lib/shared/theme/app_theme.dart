import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color _pink = Color(0xFFFF7CB0);
  static const Color _magenta = Color(0xFFDB3EFF);
  static const Color _royalPurple = Color(0xFF8166FF);
  static const Color _lemon = Color(0xFFFFD586);
  static const Color _mint = Color(0xFF6EF0D4);
  static const Color _ink = Color(0xFF09051A);
  static const Color _night = Color(0xFF04000E);
  static const Color _candyTeal = Color(0xFF62E3E1);
  static const Color _candyPeach = Color(0xFFFFB58C);
  static const Color _candySky = Color(0xFF8ED4FF);

  static const Gradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_pink, _magenta, _ink],
    stops: [0.0, 0.45, 1.0],
  );

  static const Gradient candyPulseGradient = LinearGradient(
    colors: [_pink, _candyTeal, _candySky],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient stationCardGradient = LinearGradient(
    colors: [_candySky, _pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient worldInfoGradient = LinearGradient(
    colors: [_candyPeach, _magenta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient unlockedStationGradient = LinearGradient(
    colors: [_candyTeal, _mint, _pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient lockedStationGradient = LinearGradient(
    colors: [_ink, _night],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient pageGradient = LinearGradient(
    colors: [_royalPurple, _magenta],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static final ColorScheme colorScheme =
      ColorScheme.fromSeed(
        seedColor: _pink,
        brightness: Brightness.dark,
      ).copyWith(
        secondary: _lemon,
        onSecondary: Colors.black,
        background: _ink,
        onBackground: Colors.white70,
        surface: const Color(0xFF161428),
        onSurface: Colors.white,
        surfaceVariant: const Color(0xFF2B234D),
        outline: Colors.white24,
        shadow: Colors.black87,
        surfaceTint: _royalPurple,
        inverseSurface: _night,
        inversePrimary: _candyTeal,
        outlineVariant: Colors.white12,
      );

  static final TextTheme _textTheme = ThemeData.dark().textTheme.copyWith(
    displaySmall: const TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.2,
    ),
    headlineSmall: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
    titleMedium: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    bodyMedium: const TextStyle(fontSize: 16, height: 1.4),
    bodySmall: const TextStyle(fontSize: 14),
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    textTheme: _textTheme,
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Colors.white,
      titleTextStyle: _textTheme.headlineSmall?.copyWith(
        color: Colors.white,
        letterSpacing: 0.8,
      ),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1B162F),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        textStyle: _textTheme.titleMedium,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withOpacity(0.6), width: 1.5),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        textStyle: _textTheme.bodyMedium,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white70,
        textStyle: _textTheme.bodyMedium,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _candyTeal,
      foregroundColor: _ink,
      elevation: 10,
    ),
    dividerTheme: const DividerThemeData(thickness: 1, color: Colors.white30),
  );
}
