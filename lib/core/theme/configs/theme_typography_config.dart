import 'package:material_ui/material_ui.dart';

import 'theme_colors_config.dart';

abstract final class ThemeTypographyConfig {
  static const String fontFamily = 'Nunito';
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    color: ThemeColorsConfig.ink,
    height: 1.2,
  );
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    color: ThemeColorsConfig.ink,
    height: 1.25,
  );
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation.weight(600)],
    color: ThemeColorsConfig.ink,
    height: 1.4,
  );
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    color: ThemeColorsConfig.ink,
    height: 1.2,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.weight(700)],
    color: ThemeColorsConfig.inkSoft,
    height: 1.3,
  );
}
