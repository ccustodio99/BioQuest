import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color _bubblegum = Color(0xFFFF8BD3);
  static const Color _nectarine = Color(0xFFFFC868);
  static const Color _herbalMint = Color(0xFF7CF3D8);
  static const Color _aquaForest = Color(0xFF4EE5E5);
  static const Color _aurora = Color(0xFF9F82FF);
  static const Color _midnight = Color(0xFF030014);
  static const Color _deepSpace = Color(0xFF0E0425);
  static const Color _starlight = Color(0xFFFAF6FF);
  static const Color _blossom = Color(0xFFFFF1F8);
  static const Color _inkShadow = Color(0x6612002A);

  static const Gradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_aurora, _bubblegum, _midnight],
    stops: [0.0, 0.45, 1.0],
  );

  static const Gradient candyPulseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_bubblegum, _herbalMint, _aquaForest],
  );

  static const Gradient stationCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_herbalMint, _aurora],
  );

  static const Gradient worldInfoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_nectarine, _aurora],
  );

  static const Gradient unlockedStationGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_aquaForest, _herbalMint, _bubblegum],
  );

  static const Gradient lockedStationGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_deepSpace, _midnight],
  );

  static const Gradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_aquaForest, _bubblegum],
  );

  static const Gradient appBarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_aurora, _bubblegum],
  );

  static const Gradient buttonDisabledGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1F0F3F), Color(0xFF050014)],
  );

  static final ColorScheme colorScheme =
      ColorScheme.fromSeed(
        seedColor: _bubblegum,
        brightness: Brightness.dark,
      ).copyWith(
        primary: _bubblegum,
        onPrimary: _starlight,
        primaryContainer: _aurora,
        onPrimaryContainer: _starlight,
        secondary: _nectarine,
        onSecondary: Colors.black,
        secondaryContainer: _herbalMint,
        onSecondaryContainer: Colors.black87,
        tertiary: _aquaForest,
        onTertiary: Colors.black,
        background: _midnight,
        onBackground: _blossom,
        surface: _deepSpace,
        onSurface: _starlight,
        surfaceVariant: const Color(0xFF1E1645),
        onSurfaceVariant: const Color(0xFFD8CFEF),
        outline: Colors.white38,
        shadow: _inkShadow,
        surfaceTint: _bubblegum,
        inverseSurface: const Color(0xFFF8F3FF),
        inversePrimary: _aquaForest,
        outlineVariant: Colors.white12,
      );

  static final TextTheme _textTheme = ThemeData.dark().textTheme.copyWith(
    displaySmall: const TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    ),
    headlineSmall: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
    titleMedium: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    bodyMedium: const TextStyle(fontSize: 16, height: 1.5),
    bodySmall: const TextStyle(fontSize: 14),
  );

  static const BioCandyTokens bioCandyTokens = BioCandyTokens(
    cardRadius: 26,
    pillRadius: 32,
    chipRadius: 18,
    snackBarRadius: 20,
    cardShadows: [
      BoxShadow(
        color: Color(0x1F000000),
        blurRadius: 20,
        offset: Offset(0, 12),
      ),
      BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 4)),
    ],
    buttonShadows: [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 18,
        offset: Offset(0, 10),
      ),
    ],
    appBarGradient: appBarGradient,
    stationGradient: stationCardGradient,
    worldGradient: worldInfoGradient,
    buttonGradient: candyPulseGradient,
    disabledButtonGradient: buttonDisabledGradient,
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    textTheme: _textTheme,
    scaffoldBackgroundColor: colorScheme.background,
    extensions: <ThemeExtension<dynamic>>[bioCandyTokens],
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 72,
      centerTitle: true,
      iconTheme: IconThemeData(color: colorScheme.onPrimaryContainer, size: 26),
      titleTextStyle: _textTheme.headlineSmall?.copyWith(
        color: colorScheme.onPrimaryContainer,
        letterSpacing: 0.8,
      ),
      shadowColor: colorScheme.primary.withOpacity(0.45),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surface,
      elevation: 6,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(bioCandyTokens.cardRadius),
      ),
      shadowColor: bioCandyTokens.cardShadows.first.color,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(colorScheme.primary),
        foregroundColor: MaterialStateProperty.all(colorScheme.onPrimary),
        padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
        ),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(bioCandyTokens.pillRadius),
          ),
        ),
        textStyle: MaterialStateProperty.all(
          _textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        elevation: MaterialStateProperty.resolveWith(
          (states) => states.contains(MaterialState.disabled) ? 0.0 : 12.0,
        ),
        shadowColor: MaterialStateProperty.all(colorScheme.shadow),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.resolveWith<Color?>(
          (states) => states.contains(MaterialState.disabled)
              ? colorScheme.secondary.withOpacity(0.4)
              : colorScheme.secondary,
        ),
        foregroundColor: MaterialStateProperty.all(colorScheme.onSecondary),
        padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        ),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(bioCandyTokens.pillRadius),
          ),
        ),
        textStyle: MaterialStateProperty.all(
          _textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colorScheme.secondaryContainer,
      disabledColor: colorScheme.onSurface.withOpacity(0.3),
      selectedColor: colorScheme.secondary,
      secondarySelectedColor: colorScheme.secondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(bioCandyTokens.chipRadius),
      ),
      labelStyle: _textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSecondaryContainer,
      ),
      secondaryLabelStyle: _textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSecondary,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      brightness: Brightness.dark,
      elevation: 0,
      shadowColor: Colors.transparent,
      showCheckmark: false,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.surfaceVariant.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(bioCandyTokens.snackBarRadius),
      ),
      elevation: 10,
      contentTextStyle: _textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.secondary,
      foregroundColor: colorScheme.onSecondary,
      elevation: 14,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(bioCandyTokens.pillRadius),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.onSurface.withOpacity(0.3),
    ),
    cardColor: colorScheme.surface,
  );
}

@immutable
class BioCandyTokens extends ThemeExtension<BioCandyTokens> {
  final double cardRadius;
  final double pillRadius;
  final double chipRadius;
  final double snackBarRadius;
  final List<BoxShadow> cardShadows;
  final List<BoxShadow> buttonShadows;
  final Gradient appBarGradient;
  final Gradient stationGradient;
  final Gradient worldGradient;
  final Gradient buttonGradient;
  final Gradient disabledButtonGradient;

  const BioCandyTokens({
    required this.cardRadius,
    required this.pillRadius,
    required this.chipRadius,
    required this.snackBarRadius,
    required this.cardShadows,
    required this.buttonShadows,
    required this.appBarGradient,
    required this.stationGradient,
    required this.worldGradient,
    required this.buttonGradient,
    required this.disabledButtonGradient,
  });

  @override
  BioCandyTokens copyWith({
    double? cardRadius,
    double? pillRadius,
    double? chipRadius,
    double? snackBarRadius,
    List<BoxShadow>? cardShadows,
    List<BoxShadow>? buttonShadows,
    Gradient? appBarGradient,
    Gradient? stationGradient,
    Gradient? worldGradient,
    Gradient? buttonGradient,
    Gradient? disabledButtonGradient,
  }) {
    return BioCandyTokens(
      cardRadius: cardRadius ?? this.cardRadius,
      pillRadius: pillRadius ?? this.pillRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      snackBarRadius: snackBarRadius ?? this.snackBarRadius,
      cardShadows: cardShadows ?? this.cardShadows,
      buttonShadows: buttonShadows ?? this.buttonShadows,
      appBarGradient: appBarGradient ?? this.appBarGradient,
      stationGradient: stationGradient ?? this.stationGradient,
      worldGradient: worldGradient ?? this.worldGradient,
      buttonGradient: buttonGradient ?? this.buttonGradient,
      disabledButtonGradient:
          disabledButtonGradient ?? this.disabledButtonGradient,
    );
  }

  @override
  BioCandyTokens lerp(ThemeExtension<BioCandyTokens>? other, double t) {
    if (other is! BioCandyTokens) return this;
    return BioCandyTokens(
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      pillRadius: lerpDouble(pillRadius, other.pillRadius, t)!,
      chipRadius: lerpDouble(chipRadius, other.chipRadius, t)!,
      snackBarRadius: lerpDouble(snackBarRadius, other.snackBarRadius, t)!,
      cardShadows: _lerpShadows(cardShadows, other.cardShadows, t),
      buttonShadows: _lerpShadows(buttonShadows, other.buttonShadows, t),
      appBarGradient: Gradient.lerp(appBarGradient, other.appBarGradient, t)!,
      stationGradient: Gradient.lerp(
        stationGradient,
        other.stationGradient,
        t,
      )!,
      worldGradient: Gradient.lerp(worldGradient, other.worldGradient, t)!,
      buttonGradient: Gradient.lerp(buttonGradient, other.buttonGradient, t)!,
      disabledButtonGradient: Gradient.lerp(
        disabledButtonGradient,
        other.disabledButtonGradient,
        t,
      )!,
    );
  }

  static List<BoxShadow> _lerpShadows(
    List<BoxShadow> a,
    List<BoxShadow> b,
    double t,
  ) {
    final length = math.max(a.length, b.length);
    final result = <BoxShadow>[];
    for (var i = 0; i < length; i++) {
      final first = i < a.length
          ? a[i]
          : const BoxShadow(color: Colors.transparent);
      final second = i < b.length
          ? b[i]
          : const BoxShadow(color: Colors.transparent);
      result.add(BoxShadow.lerp(first, second, t)!);
    }
    return result;
  }
}
