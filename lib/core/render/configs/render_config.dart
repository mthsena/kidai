import '../../theme/configs/theme_palette_config.dart';

abstract final class RenderConfig {
  static const int outline = ThemePaletteConfig.ink;
  static const int sky = ThemePaletteConfig.sky;
  static const int sunlight = 0xFFF0D2;
  static const int textureTint = ThemePaletteConfig.white;
  static const double textureAlphaTest = 0.5;
  static const int hemisphereGround = 0x5F9446;
  static const double hemisphereIntensity = 0.55;
  static const double sunIntensity = 0.7;
  static const double sunX = 8;
  static const double sunY = 14;
  static const double sunZ = 6;
  static const double simpleShadowMapSize = 1024;
  static const double softShadowMapSize = 2048;
  static const double shadowNear = 1;
  static const double shadowFar = 60;
  static const double shadowBias = -0.0008;
  static const double shadowNormalBias = 0.04;
  static const List<int> toonGradientSteps = [
    110,
    185,
    255,
  ];
}
