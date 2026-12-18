import '../../../core/theme/configs/theme_palette_config.dart';

abstract final class WorldPaletteConfig {
  static const int sky = ThemePaletteConfig.sky;
  static const int outline = ThemePaletteConfig.ink;
  static const int fog = 0xC9E8FA;
  static const int grass = ThemePaletteConfig.grass;
  static const int path = 0xE2C48A;
  static const int water = 0x2BA6DE;
  static const int trunk = 0x75492B;
  static const int leafGreen = 0x3E9F3E;
  static const int leafLime = 0x6DBB34;
  static const int leafPink = 0xD9609F;
  static const int leafGold = ThemePaletteConfig.sunshine;
  static const int pine = 0x2A7F45;
  static const int bush = 0x3A9640;
  static const int rock = 0xA39E95;
  static const int stem = 0x3D8732;
  static const int flowerRed = ThemePaletteConfig.coral;
  static const int flowerYellow = ThemePaletteConfig.sunshine;
  static const int flowerPurple = ThemePaletteConfig.lilac;
  static const int flowerWhite = ThemePaletteConfig.cream;
  static const int wood = 0x9C643A;
  static const int lampMetal = ThemePaletteConfig.lagoon;
  static const int lampGlow = 0xFFF1B8;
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
