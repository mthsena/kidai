import 'package:material_ui/material_ui.dart';

import 'theme_palette_config.dart';

abstract final class ThemeColorsConfig {
  static const int opaqueAlpha = 0xFF000000;
  static const int translucentAlpha = 0xE6000000;
  static const Color ink = Color(opaqueAlpha | ThemePaletteConfig.ink);
  static const Color inkSoft = Color(opaqueAlpha | ThemePaletteConfig.inkSoft);
  static const Color surface = Color(opaqueAlpha | ThemePaletteConfig.cream);
  static const Color surfaceTranslucent = Color(translucentAlpha | ThemePaletteConfig.cream);
  static const Color primary = Color(opaqueAlpha | ThemePaletteConfig.sunshine);
  static const Color primaryGlow = Color(opaqueAlpha | ThemePaletteConfig.sunshineGlow);
  static const Color onPrimary = ink;
  static const Color secondary = Color(opaqueAlpha | ThemePaletteConfig.lagoon);
  static const Color onSecondary = Color(opaqueAlpha | ThemePaletteConfig.white);
  static const Color coral = Color(opaqueAlpha | ThemePaletteConfig.coral);
  static const Color sky = Color(opaqueAlpha | ThemePaletteConfig.skyDeep);
  static const Color grass = Color(opaqueAlpha | ThemePaletteConfig.grass);
  static const Color lilac = Color(opaqueAlpha | ThemePaletteConfig.lilac);
  static const Color disabled = Color(opaqueAlpha | ThemePaletteConfig.disabled);
  static const Color onDisabled = Color(opaqueAlpha | ThemePaletteConfig.onDisabled);
  static const Color outline = Color(opaqueAlpha | ThemePaletteConfig.beige);
  static const Color rim = outline;
  static const Color shadow = Color(0x2E1B2A4E);
  static const Color glass = Color(0x80FFFFFF);
  static const Color veil = Color(0x661B2A4E);
  static const Color portraitShade = Color(0x1F000000);
  static const Color selectedShade = Color(0x59000000);
  static const Color glassBorder = Color(0xE6FFFFFF);
  static const Color highlight = Color(0x66FFFFFF);
  static const Color highlightClear = Color(0x00FFFFFF);
  static const Color white = Color(opaqueAlpha | ThemePaletteConfig.white);
  static const Color splash = Color(opaqueAlpha | ThemePaletteConfig.black);
  static const Color nameplateShadow = Color(0xE6000000);
  static const Color sceneLoading = Color(opaqueAlpha | ThemePaletteConfig.sky);
}
