import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

const MapDepthTaperConfig kDefaultMapDepthTaperConfig = MapDepthTaperConfig();
const MapDepthStyleConfig kDefaultMapDepthStyleConfig = MapDepthStyleConfig();
const MapAtmosphereConfig kDefaultMapAtmosphereConfig = MapAtmosphereConfig();

@immutable
class MapDepthModel {
  const MapDepthModel({
    required double contentHeight,
    this.taperConfig = kDefaultMapDepthTaperConfig,
    this.styleConfig = kDefaultMapDepthStyleConfig,
  }) : _contentHeight = contentHeight <= 0 ? 1.0 : contentHeight;

  final double _contentHeight;
  final MapDepthTaperConfig taperConfig;
  final MapDepthStyleConfig styleConfig;

  double get contentHeight => _contentHeight;

  double normalizedDepth(double y) {
    return (y / _contentHeight).clamp(0.0, 1.0);
  }

  double scaleForY(double y) {
    final depthT = normalizedDepth(y);
    return taperConfig.nodeScaleForDepth(depthT);
  }

  double pathWidthForY(double y) {
    final depthT = normalizedDepth(y);
    return taperConfig.pathWidthForDepth(depthT);
  }

  MapDepthStyleInfo styleInfoForY(double y) {
    final depthT = normalizedDepth(y);
    final styleValues = styleConfig.valuesForDepth(depthT);
    return MapDepthStyleInfo(
      depthT: depthT,
      scale: scaleForY(y),
      colorFilter: styleValues.colorFilter,
      opacity: styleValues.opacity,
      blurSigma: styleValues.blurSigma,
      atmosphereConfig: styleConfig.atmosphereConfig,
    );
  }
}

@immutable
class MapDepthStyleInfo {
  const MapDepthStyleInfo({
    required this.depthT,
    required this.scale,
    required this.colorFilter,
    required this.opacity,
    required this.blurSigma,
    required this.atmosphereConfig,
  });

  final double depthT;
  final double scale;
  final ColorFilter colorFilter;
  final double opacity;
  final double blurSigma;
  final MapAtmosphereConfig atmosphereConfig;
}

@immutable
class MapDepthStyleConfig {
  const MapDepthStyleConfig({
    this.styleCurve = Curves.easeOut,
    this.minSaturation = 0.88,
    this.maxSaturation = 1.00,
    this.minContrast = 0.92,
    this.maxContrast = 1.00,
    this.minOpacity = 0.82,
    this.maxOpacity = 1.00,
    this.minBlurSigma = 0.0,
    this.maxBlurSigma = 1.6,
    this.hazeColor = const Color(0xFFDCE9FF),
    this.hazeTopOpacity = 0.22,
    this.hazeBottomOpacity = 0.06,
    this.hazeStops = const [0.0, 0.35, 1.0],
    this.atmosphereConfig = kDefaultMapAtmosphereConfig,
  });

  final Curve styleCurve;
  final double minSaturation;
  final double maxSaturation;
  final double minContrast;
  final double maxContrast;
  final double minOpacity;
  final double maxOpacity;
  final double minBlurSigma;
  final double maxBlurSigma;
  final Color hazeColor;
  final double hazeTopOpacity;
  final double hazeBottomOpacity;
  final List<double> hazeStops;
  final MapAtmosphereConfig atmosphereConfig;

  MapDepthStyleValues valuesForDepth(double depthT) {
    final styleT = styleCurve.transform(depthT);
    final saturation =
        lerpDouble(minSaturation, maxSaturation, styleT) ?? minSaturation;
    final contrast =
        lerpDouble(minContrast, maxContrast, styleT) ?? minContrast;
    final opacity = lerpDouble(minOpacity, maxOpacity, styleT) ?? minOpacity;
    final blurWeight = (1.0 - styleT).clamp(0.0, 1.0);
    final blurSigma =
        lerpDouble(minBlurSigma, maxBlurSigma, blurWeight) ?? minBlurSigma;

    return MapDepthStyleValues(
      colorFilter: ColorFilter.matrix(buildColorMatrix(saturation, contrast)),
      opacity: opacity.clamp(atmosphereConfig.minNodeOpacity, 1.0),
      blurSigma: blurSigma,
    );
  }
}

@immutable
class MapDepthTaperConfig {
  const MapDepthTaperConfig({
    this.depthCurve = Curves.easeInOut,
    this.minNodeScale = 0.78,
    this.maxNodeScale = 1.12,
    this.minPathWidth = 18.0,
    this.maxPathWidth = 30.0,
  });

  final Curve depthCurve;
  final double minNodeScale;
  final double maxNodeScale;
  final double minPathWidth;
  final double maxPathWidth;

  double _easedDepth(double depthT) =>
      depthCurve.transform(depthT.clamp(0.0, 1.0));

  double nodeScaleForDepth(double depthT) =>
      lerpDouble(minNodeScale, maxNodeScale, _easedDepth(depthT)) ??
      minNodeScale;

  double pathWidthForDepth(double depthT) =>
      lerpDouble(minPathWidth, maxPathWidth, _easedDepth(depthT)) ??
      minPathWidth;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapDepthTaperConfig &&
          other.depthCurve == depthCurve &&
          other.minNodeScale == minNodeScale &&
          other.maxNodeScale == maxNodeScale &&
          other.minPathWidth == minPathWidth &&
          other.maxPathWidth == maxPathWidth;

  @override
  int get hashCode => Object.hash(
    depthCurve,
    minNodeScale,
    maxNodeScale,
    minPathWidth,
    maxPathWidth,
  );
}

@immutable
class MapDepthStyleValues {
  const MapDepthStyleValues({
    required this.colorFilter,
    required this.opacity,
    required this.blurSigma,
  });

  final ColorFilter colorFilter;
  final double opacity;
  final double blurSigma;
}

@immutable
class MapAtmosphereConfig {
  const MapAtmosphereConfig({
    this.minPathOpacity = 0.45,
    this.minNodeOpacity = 0.80,
    this.decorationFadeStrength = 0.65,
    this.currentNodeContrastBoost = 0.15,
  });

  final double minPathOpacity;
  final double minNodeOpacity;
  final double decorationFadeStrength;
  final double currentNodeContrastBoost;
}

List<double> buildColorMatrix(double saturation, double contrast) {
  final invSat = 1.0 - saturation;
  final red = 0.2126 * invSat;
  final green = 0.7152 * invSat;
  final blue = 0.0722 * invSat;
  final bias = (1.0 - contrast) * 0.5 * 255.0;

  return [
    (red + saturation) * contrast,
    green * contrast,
    blue * contrast,
    0,
    bias,
    red * contrast,
    (green + saturation) * contrast,
    blue * contrast,
    0,
    bias,
    red * contrast,
    green * contrast,
    (blue + saturation) * contrast,
    0,
    bias,
    0,
    0,
    0,
    1,
    0,
  ];
}
