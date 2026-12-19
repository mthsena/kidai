import '../configs/settings_config.dart';
import 'settings_fps_limit_model.dart';
import 'settings_hud_anchor_model.dart';
import 'settings_hud_axis_model.dart';
import 'settings_hud_side_model.dart';
import 'settings_preset_model.dart';
import 'settings_quality_model.dart';
import 'settings_resolution_model.dart';
import 'settings_shadow_model.dart';

class SettingsModel {
  final SettingsQuality quality;
  final SettingsQuality autoLevel;
  final SettingsResolution resolution;
  final SettingsShadow shadow;
  final SettingsFpsLimit fpsLimit;
  final double brightness;
  final bool showFps;
  final bool showPerformance;
  final bool outlines;
  final bool fog;
  final bool glassBlur;
  final double glassTransparency;
  final double controlsTransparency;
  final double hudTransparency;
  final bool showMinimap;
  final bool showClock;
  final double minimapScale;
  final SettingsHudSide cardSide;
  final SettingsHudAnchor statusAnchor;
  final SettingsHudAxis statusAxis;
  final SettingsHudAnchor menusAnchor;
  final SettingsHudAxis menusAxis;

  const SettingsModel({
    required this.quality,
    required this.autoLevel,
    required this.resolution,
    required this.shadow,
    required this.fpsLimit,
    required this.brightness,
    required this.showFps,
    required this.showPerformance,
    required this.outlines,
    required this.fog,
    required this.glassBlur,
    required this.glassTransparency,
    required this.controlsTransparency,
    required this.hudTransparency,
    required this.showMinimap,
    required this.showClock,
    required this.minimapScale,
    required this.cardSide,
    required this.statusAnchor,
    required this.statusAxis,
    required this.menusAnchor,
    required this.menusAxis,
  });

  factory SettingsModel.defaults({
    required SettingsQuality startLevel,
  }) {
    final SettingsPresetModel preset = SettingsConfig.presets[startLevel]!;
    return SettingsModel(
      quality: SettingsQuality.automatic,
      autoLevel: startLevel,
      resolution: preset.resolution,
      shadow: preset.shadow,
      fpsLimit: preset.fpsLimit,
      brightness: SettingsConfig.defaultBrightness,
      showFps: false,
      showPerformance: false,
      outlines: true,
      fog: true,
      glassBlur: preset.glassBlur,
      glassTransparency: SettingsConfig.defaultGlassTransparency,
      controlsTransparency: 0,
      hudTransparency: 0,
      showMinimap: true,
      showClock: true,
      minimapScale: 1,
      cardSide: SettingsHudSide.left,
      statusAnchor: SettingsHudAnchor.card,
      statusAxis: SettingsHudAxis.horizontal,
      menusAnchor: SettingsHudAnchor.minimap,
      menusAxis: SettingsHudAxis.vertical,
    );
  }

  factory SettingsModel.fromMap({
    required Map<String, dynamic> map,
    required SettingsModel fallback,
  }) {
    return SettingsModel(
      quality: SettingsQuality.parse(value: map[SettingsConfig.qualityKey], fallback: fallback.quality),
      autoLevel: SettingsQuality.parse(value: map[SettingsConfig.autoLevelKey], fallback: fallback.autoLevel),
      resolution: SettingsResolution.parse(value: map[SettingsConfig.resolutionKey], fallback: fallback.resolution),
      shadow: SettingsShadow.parse(value: map[SettingsConfig.shadowKey], fallback: fallback.shadow),
      fpsLimit: SettingsFpsLimit.parse(value: map[SettingsConfig.fpsLimitKey], fallback: fallback.fpsLimit),
      brightness: _number(
        value: map[SettingsConfig.brightnessKey],
        fallback: fallback.brightness,
        min: SettingsConfig.minBrightness,
        max: SettingsConfig.maxBrightness,
      ),
      showFps: _flag(value: map[SettingsConfig.showFpsKey], fallback: fallback.showFps),
      showPerformance: _flag(value: map[SettingsConfig.showPerformanceKey], fallback: fallback.showPerformance),
      outlines: _flag(value: map[SettingsConfig.outlinesKey], fallback: fallback.outlines),
      fog: _flag(value: map[SettingsConfig.fogKey], fallback: fallback.fog),
      glassBlur: _flag(value: map[SettingsConfig.glassBlurKey], fallback: fallback.glassBlur),
      glassTransparency: _number(
        value: map[SettingsConfig.glassTransparencyKey],
        fallback: fallback.glassTransparency,
        min: 0,
        max: 1,
      ),
      controlsTransparency: _number(
        value: map[SettingsConfig.controlsTransparencyKey],
        fallback: fallback.controlsTransparency,
        min: 0,
        max: 1,
      ),
      hudTransparency: _number(
        value: map[SettingsConfig.hudTransparencyKey],
        fallback: fallback.hudTransparency,
        min: 0,
        max: 1,
      ),
      showMinimap: _flag(value: map[SettingsConfig.showMinimapKey], fallback: fallback.showMinimap),
      showClock: _flag(value: map[SettingsConfig.showClockKey], fallback: fallback.showClock),
      minimapScale: _number(
        value: map[SettingsConfig.minimapScaleKey],
        fallback: fallback.minimapScale,
        min: SettingsConfig.minMinimapScale,
        max: SettingsConfig.maxMinimapScale,
      ),
      cardSide: SettingsHudSide.parse(value: map[SettingsConfig.cardSideKey], fallback: fallback.cardSide),
      statusAnchor: SettingsHudAnchor.parse(
        value: map[SettingsConfig.statusAnchorKey],
        fallback: fallback.statusAnchor,
      ),
      statusAxis: SettingsHudAxis.parse(value: map[SettingsConfig.statusAxisKey], fallback: fallback.statusAxis),
      menusAnchor: SettingsHudAnchor.parse(value: map[SettingsConfig.menusAnchorKey], fallback: fallback.menusAnchor),
      menusAxis: SettingsHudAxis.parse(value: map[SettingsConfig.menusAxisKey], fallback: fallback.menusAxis),
    );
  }

  static double _number({
    required Object? value,
    required double fallback,
    required double min,
    required double max,
  }) {
    if (value is num) {
      return value.toDouble().clamp(min, max);
    }
    return fallback;
  }

  static bool _flag({
    required Object? value,
    required bool fallback,
  }) {
    if (value is bool) {
      return value;
    }
    return fallback;
  }

  Map<String, dynamic> toMap() {
    return {
      SettingsConfig.qualityKey: quality.name,
      SettingsConfig.autoLevelKey: autoLevel.name,
      SettingsConfig.resolutionKey: resolution.name,
      SettingsConfig.shadowKey: shadow.name,
      SettingsConfig.fpsLimitKey: fpsLimit.name,
      SettingsConfig.brightnessKey: brightness,
      SettingsConfig.showFpsKey: showFps,
      SettingsConfig.showPerformanceKey: showPerformance,
      SettingsConfig.outlinesKey: outlines,
      SettingsConfig.fogKey: fog,
      SettingsConfig.glassBlurKey: glassBlur,
      SettingsConfig.glassTransparencyKey: glassTransparency,
      SettingsConfig.controlsTransparencyKey: controlsTransparency,
      SettingsConfig.hudTransparencyKey: hudTransparency,
      SettingsConfig.showMinimapKey: showMinimap,
      SettingsConfig.showClockKey: showClock,
      SettingsConfig.minimapScaleKey: minimapScale,
      SettingsConfig.cardSideKey: cardSide.name,
      SettingsConfig.statusAnchorKey: statusAnchor.name,
      SettingsConfig.statusAxisKey: statusAxis.name,
      SettingsConfig.menusAnchorKey: menusAnchor.name,
      SettingsConfig.menusAxisKey: menusAxis.name,
    };
  }

  SettingsModel withValues({
    required Map<String, Object> values,
  }) {
    return SettingsModel.fromMap(map: {...toMap(), ...values}, fallback: this);
  }

  SettingsModel withPreset({
    required SettingsPresetModel preset,
  }) {
    return withValues(
      values: {
        SettingsConfig.resolutionKey: preset.resolution.name,
        SettingsConfig.shadowKey: preset.shadow.name,
        SettingsConfig.fpsLimitKey: preset.fpsLimit.name,
        SettingsConfig.glassBlurKey: preset.glassBlur,
      },
    );
  }

  double get glassOpacity {
    final double opacity = 1 - glassTransparency;
    return opacity < SettingsConfig.minGlassOpacity ? SettingsConfig.minGlassOpacity : opacity;
  }

  double get hudOpacity {
    return 1 - hudTransparency;
  }

  double get controlsOpacity {
    return (1 - controlsTransparency) * hudOpacity;
  }
}
