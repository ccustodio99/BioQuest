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
  static const Color _scrimInk = Color(0xFF0B041F);

  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x33000000),
    blurRadius: 24,
    offset: Offset(0, 14),
  );

  static const BoxShadow glowShadow = BoxShadow(
    color: Color(0x55FF8BD3),
    blurRadius: 28,
    spreadRadius: 1.5,
    offset: Offset(0, 10),
  );

  static const double minTapTargetSize = 52.0;
  static const double panelScrimOpacity = 0.46;
  static const double standardCornerRadius = 24.0;
  static const List<BoxShadow> standardShadowPreset = [softShadow, glowShadow];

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

  static const Gradient primaryCtaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_nectarine, _bubblegum, _aurora],
    stops: [0.0, 0.55, 1.0],
  );

  static const Gradient panelSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xCC170A37), Color(0xCC2A0E4E)],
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

  static const Gradient failureGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9A8A), Color(0xFFFF6B6B)],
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
    panelRadius: standardCornerRadius,
    buttonRadius: 999,
    cardRadius: 26,
    pillRadius: 999,
    chipRadius: 18,
    snackBarRadius: 20,
    softShadow: softShadow,
    glowShadow: glowShadow,
    cardShadows: [softShadow, glowShadow],
    buttonShadows: [softShadow, glowShadow],
    appBarGradient: appBarGradient,
    stationGradient: stationCardGradient,
    worldGradient: worldInfoGradient,
    buttonGradient: primaryCtaGradient,
    primaryCtaGradient: primaryCtaGradient,
    panelGradient: panelSurfaceGradient,
    disabledButtonGradient: buttonDisabledGradient,
    scrimOpacity: 0.46,
    vignetteOpacity: 0.62,
    scrimColor: _scrimInk,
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
        borderRadius: BorderRadius.circular(bioCandyTokens.panelRadius),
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
            borderRadius: BorderRadius.circular(bioCandyTokens.buttonRadius),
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
            borderRadius: BorderRadius.circular(bioCandyTokens.buttonRadius),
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
        borderRadius: BorderRadius.circular(bioCandyTokens.buttonRadius),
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
  final double panelRadius;
  final double buttonRadius;
  final double cardRadius;
  final double pillRadius;
  final double chipRadius;
  final double snackBarRadius;
  final BoxShadow softShadow;
  final BoxShadow glowShadow;
  final List<BoxShadow> cardShadows;
  final List<BoxShadow> buttonShadows;
  final Gradient appBarGradient;
  final Gradient stationGradient;
  final Gradient worldGradient;
  final Gradient buttonGradient;
  final Gradient primaryCtaGradient;
  final Gradient panelGradient;
  final Gradient disabledButtonGradient;
  final double scrimOpacity;
  final double vignetteOpacity;
  final Color scrimColor;

  const BioCandyTokens({
    required this.panelRadius,
    required this.buttonRadius,
    required this.cardRadius,
    required this.pillRadius,
    required this.chipRadius,
    required this.snackBarRadius,
    required this.softShadow,
    required this.glowShadow,
    required this.cardShadows,
    required this.buttonShadows,
    required this.appBarGradient,
    required this.stationGradient,
    required this.worldGradient,
    required this.buttonGradient,
    required this.primaryCtaGradient,
    required this.panelGradient,
    required this.disabledButtonGradient,
    required this.scrimOpacity,
    required this.vignetteOpacity,
    required this.scrimColor,
  });

  @override
  BioCandyTokens copyWith({
    double? panelRadius,
    double? buttonRadius,
    double? cardRadius,
    double? pillRadius,
    double? chipRadius,
    double? snackBarRadius,
    BoxShadow? softShadow,
    BoxShadow? glowShadow,
    List<BoxShadow>? cardShadows,
    List<BoxShadow>? buttonShadows,
    Gradient? appBarGradient,
    Gradient? stationGradient,
    Gradient? worldGradient,
    Gradient? buttonGradient,
    Gradient? primaryCtaGradient,
    Gradient? panelGradient,
    Gradient? disabledButtonGradient,
    double? scrimOpacity,
    double? vignetteOpacity,
    Color? scrimColor,
  }) {
    return BioCandyTokens(
      panelRadius: panelRadius ?? this.panelRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      cardRadius: cardRadius ?? this.cardRadius,
      pillRadius: pillRadius ?? this.pillRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      snackBarRadius: snackBarRadius ?? this.snackBarRadius,
      softShadow: softShadow ?? this.softShadow,
      glowShadow: glowShadow ?? this.glowShadow,
      cardShadows: cardShadows ?? this.cardShadows,
      buttonShadows: buttonShadows ?? this.buttonShadows,
      appBarGradient: appBarGradient ?? this.appBarGradient,
      stationGradient: stationGradient ?? this.stationGradient,
      worldGradient: worldGradient ?? this.worldGradient,
      buttonGradient: buttonGradient ?? this.buttonGradient,
      primaryCtaGradient: primaryCtaGradient ?? this.primaryCtaGradient,
      panelGradient: panelGradient ?? this.panelGradient,
      disabledButtonGradient:
          disabledButtonGradient ?? this.disabledButtonGradient,
      scrimOpacity: scrimOpacity ?? this.scrimOpacity,
      vignetteOpacity: vignetteOpacity ?? this.vignetteOpacity,
      scrimColor: scrimColor ?? this.scrimColor,
    );
  }

  @override
  BioCandyTokens lerp(ThemeExtension<BioCandyTokens>? other, double t) {
    if (other is! BioCandyTokens) return this;
    return BioCandyTokens(
      panelRadius: lerpDouble(panelRadius, other.panelRadius, t)!,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      pillRadius: lerpDouble(pillRadius, other.pillRadius, t)!,
      chipRadius: lerpDouble(chipRadius, other.chipRadius, t)!,
      snackBarRadius: lerpDouble(snackBarRadius, other.snackBarRadius, t)!,
      softShadow: BoxShadow.lerp(softShadow, other.softShadow, t)!,
      glowShadow: BoxShadow.lerp(glowShadow, other.glowShadow, t)!,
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
      primaryCtaGradient: Gradient.lerp(
        primaryCtaGradient,
        other.primaryCtaGradient,
        t,
      )!,
      panelGradient: Gradient.lerp(panelGradient, other.panelGradient, t)!,
      disabledButtonGradient: Gradient.lerp(
        disabledButtonGradient,
        other.disabledButtonGradient,
        t,
      )!,
      scrimOpacity: lerpDouble(scrimOpacity, other.scrimOpacity, t)!,
      vignetteOpacity: lerpDouble(vignetteOpacity, other.vignetteOpacity, t)!,
      scrimColor: Color.lerp(scrimColor, other.scrimColor, t)!,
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
