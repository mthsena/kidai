import '../models/settings_fps_limit_model.dart';
import '../models/settings_preset_model.dart';
import '../models/settings_quality_model.dart';
import '../models/settings_resolution_model.dart';
import '../models/settings_shadow_model.dart';

abstract final class SettingsConfig {
  static const String storageKey = 'game_settings';
  static const String qualityKey = 'quality';
  static const String autoLevelKey = 'auto_level';
  static const String resolutionKey = 'resolution';
  static const String shadowKey = 'shadow';
  static const String fpsLimitKey = 'fps_limit';
  static const String brightnessKey = 'brightness';
  static const String showFpsKey = 'show_fps';
  static const String showPerformanceKey = 'show_performance';
  static const String outlinesKey = 'outlines';
  static const String fogKey = 'fog';
  static const String glassBlurKey = 'glass_blur';
  static const String glassTransparencyKey = 'glass_transparency';
  static const String controlsTransparencyKey = 'controls_transparency';
  static const String hudTransparencyKey = 'hud_transparency';
  static const String showMinimapKey = 'show_minimap';
  static const String showClockKey = 'show_clock';
  static const String minimapScaleKey = 'minimap_scale';
  static const String cardSideKey = 'card_side';
  static const String statusAnchorKey = 'status_anchor';
  static const String statusAxisKey = 'status_axis';
  static const String menusAnchorKey = 'menus_anchor';
  static const String menusAxisKey = 'menus_axis';
  static const double minMinimapScale = 0.5;
  static const double maxMinimapScale = 1;
  static const SettingsQuality mobileStartLevel = SettingsQuality.medium;
  static const SettingsQuality desktopLevel = SettingsQuality.maximum;
  static const double defaultBrightness = 1;
  static const double minBrightness = 0.5;
  static const double maxBrightness = 1.5;
  static const double defaultGlassTransparency = 0.5;
  static const double minGlassOpacity = 0.2;
  static const double autoWarmupSeconds = 1.5;
  static const double autoWindowSeconds = 4;
  static const double autoMinRatio = 0.75;
  static const int autoUnlimitedTargetFps = 60;
  static const Map<SettingsQuality, SettingsPresetModel> presets = {
    SettingsQuality.low: SettingsPresetModel(
      resolution: SettingsResolution.p540,
      shadow: SettingsShadow.off,
      fpsLimit: SettingsFpsLimit.fps30,
      glassBlur: false,
    ),
    SettingsQuality.medium: SettingsPresetModel(
      resolution: SettingsResolution.p720,
      shadow: SettingsShadow.simple,
      fpsLimit: SettingsFpsLimit.fps60,
      glassBlur: false,
    ),
    SettingsQuality.high: SettingsPresetModel(
      resolution: SettingsResolution.p900,
      shadow: SettingsShadow.simple,
      fpsLimit: SettingsFpsLimit.fps60,
      glassBlur: true,
    ),
    SettingsQuality.maximum: SettingsPresetModel(
      resolution: SettingsResolution.native,
      shadow: SettingsShadow.soft,
      fpsLimit: SettingsFpsLimit.unlimited,
      glassBlur: true,
    ),
  };
}
