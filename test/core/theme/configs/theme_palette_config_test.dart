import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/theme/configs/theme_colors_config.dart';
import 'package:skooland/game/world/configs/world_palette_config.dart';

void main() {
  int opaque(int rgb) {
    return ThemeColorsConfig.opaqueAlpha | rgb;
  }

  test('usa a mesma tinta nos textos da interface e nos contornos da cena', () {
    expect(ThemeColorsConfig.ink.toARGB32(), opaque(WorldPaletteConfig.outline));
  });

  test('usa o mesmo céu no carregamento e no fundo da cena', () {
    expect(ThemeColorsConfig.sceneLoading.toARGB32(), opaque(WorldPaletteConfig.sky));
  });

  test('compartilha os tons de destaque entre botões e cenário', () {
    expect(ThemeColorsConfig.primary.toARGB32(), opaque(WorldPaletteConfig.flowerYellow));
    expect(ThemeColorsConfig.coral.toARGB32(), opaque(WorldPaletteConfig.flowerRed));
    expect(ThemeColorsConfig.lilac.toARGB32(), opaque(WorldPaletteConfig.flowerPurple));
    expect(ThemeColorsConfig.grass.toARGB32(), opaque(WorldPaletteConfig.grass));
    expect(ThemeColorsConfig.surface.toARGB32(), opaque(WorldPaletteConfig.flowerWhite));
    expect(ThemeColorsConfig.secondary.toARGB32(), opaque(WorldPaletteConfig.lampMetal));
  });
}
