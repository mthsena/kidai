import 'settings_fps_limit_model.dart';
import 'settings_resolution_model.dart';
import 'settings_shadow_model.dart';

class SettingsPresetModel {
  final SettingsResolution resolution;
  final SettingsShadow shadow;
  final SettingsFpsLimit fpsLimit;
  final bool glassBlur;

  const SettingsPresetModel({
    required this.resolution,
    required this.shadow,
    required this.fpsLimit,
    required this.glassBlur,
  });
}
