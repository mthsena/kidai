import 'package:material_ui/material_ui.dart';

import 'theme_colors_config.dart';

abstract final class ThemeTypographyConfig {
  static const String fontFamily = 'Nunito';
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation.weight(900)],
    color: ThemeColorsConfig.ink,
    height: 1.2,
  );
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    color: ThemeColorsConfig.ink,
    height: 1.25,
  );
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation.weight(600)],
    color: ThemeColorsConfig.ink,
    height: 1.4,
  );
  static const TextStyle link = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    color: ThemeColorsConfig.secondary,
    height: 1.4,
  );
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation.weight(900)],
    color: ThemeColorsConfig.ink,
    height: 1.2,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.weight(700)],
    color: ThemeColorsConfig.inkSoft,
    height: 1.3,
  );
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation.weight(900)],
    color: ThemeColorsConfig.ink,
    height: 1.1,
  );
  static const TextStyle clock = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation.weight(900)],
    color: ThemeColorsConfig.white,
    height: 1.1,
    shadows: [
      Shadow(color: ThemeColorsConfig.nameplateShadow, offset: Offset(0, 1.5), blurRadius: 3),
      Shadow(color: ThemeColorsConfig.nameplateShadow, blurRadius: 1),
    ],
  );
  static const TextStyle nameplate = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation.weight(900)],
    color: ThemeColorsConfig.white,
    height: 1.1,
    shadows: [
      Shadow(color: ThemeColorsConfig.nameplateShadow, offset: Offset(0, 1.5), blurRadius: 3),
      Shadow(color: ThemeColorsConfig.nameplateShadow, blurRadius: 1),
    ],
  );
}
