import '../../../core/theme/configs/theme_palette_config.dart';

abstract final class WorldPaletteConfig {
  static const int sky = ThemePaletteConfig.sky;
  static const int outline = ThemePaletteConfig.ink;
  static const int fog = 0xDDF2FF;
  static const int grass = ThemePaletteConfig.grass;
  static const int path = 0xF2DDA8;
  static const int water = 0x5CC6EE;
  static const int trunk = 0x9B6A43;
  static const int leafGreen = 0x5DBE4C;
  static const int leafLime = 0x9AD94F;
  static const int leafPink = 0xF5A3C7;
  static const int leafGold = ThemePaletteConfig.sunshine;
  static const int pine = 0x3FA45B;
  static const int bush = 0x58B347;
  static const int rock = 0xB8B3C8;
  static const int stem = 0x4E9A3C;
  static const int flowerRed = ThemePaletteConfig.coral;
  static const int flowerYellow = ThemePaletteConfig.sunshine;
  static const int flowerPurple = ThemePaletteConfig.lilac;
  static const int flowerWhite = ThemePaletteConfig.cream;
  static const int wood = 0xB97A4A;
  static const int lampMetal = ThemePaletteConfig.lagoon;
  static const int lampGlow = 0xFFF1B8;
  static const int tapMarker = ThemePaletteConfig.cream;
  static const List<int> roundTreeLeaves = [
    leafGreen,
    leafLime,
  ];
  static const List<int> flowers = [
    flowerRed,
    flowerYellow,
    flowerPurple,
    flowerWhite,
  ];
}
