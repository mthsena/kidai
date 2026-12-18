import 'package:material_ui/material_ui.dart';

abstract final class ThemeScaleConfig {
  static const double baseHeight = 500;
  static const double minScale = 0.7;
  static const double maxScale = 1.4;

  static double scaleOf({
    required Size size,
  }) {
    if (size.isEmpty) {
      return 1;
    }
    return (size.shortestSide / baseHeight).clamp(minScale, maxScale).toDouble();
  }
}
