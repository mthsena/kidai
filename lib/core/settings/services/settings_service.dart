import 'package:flutter/foundation.dart';

import '../../log/services/log_service.dart';
import '../configs/settings_config.dart';
import '../models/settings_fps_limit_model.dart';
import '../models/settings_model.dart';
import '../models/settings_quality_model.dart';
import '../models/settings_resolution_model.dart';
import '../models/settings_shadow_model.dart';
import 'settings_storage_service.dart';

class SettingsService {
  final SettingsStorageService storageService;
  final LogService logService;
  final bool isMobile;
  late final ValueNotifier<SettingsModel> settings = ValueNotifier<SettingsModel>(defaults);

  SettingsService({
    required this.storageService,
    required this.logService,
    required this.isMobile,
  });

  SettingsQuality get startLevel {
    return isMobile ? SettingsConfig.mobileStartLevel : SettingsConfig.desktopLevel;
  }

  SettingsModel get defaults {
    return SettingsModel.defaults(startLevel: startLevel);
  }

  Future<void> load() async {
    settings.value = await storageService.read(fallback: defaults);
    logService.send(
      'settings_loaded quality=${settings.value.quality.name} level=${settings.value.autoLevel.name} '
      'resolution=${settings.value.resolution.name} shadow=${settings.value.shadow.name}',
    );
  }

  void chooseQuality({
    required SettingsQuality quality,
  }) {
    if (quality == SettingsQuality.custom) {
      return;
    }
    if (quality == SettingsQuality.automatic) {
      _save(
        settings.value
            .withValues(
              values: {
                SettingsConfig.qualityKey: quality.name,
                SettingsConfig.autoLevelKey: startLevel.name,
              },
            )
            .withPreset(preset: SettingsConfig.presets[startLevel]!),
      );
      return;
    }
    _save(
      settings.value
          .withValues(values: {SettingsConfig.qualityKey: quality.name})
          .withPreset(preset: SettingsConfig.presets[quality]!),
    );
  }

  bool stepDownAutomatic() {
    final SettingsModel current = settings.value;
    if (current.quality != SettingsQuality.automatic || current.autoLevel == current.autoLevel.lower) {
      return false;
    }
    final SettingsQuality level = current.autoLevel.lower;
    _save(
      current
          .withValues(values: {SettingsConfig.autoLevelKey: level.name})
          .withPreset(preset: SettingsConfig.presets[level]!),
    );
    logService.send('settings_auto_step_down level=${level.name}');
    return true;
  }

  void setResolution({
    required SettingsResolution resolution,
  }) {
    _savePresetField(key: SettingsConfig.resolutionKey, value: resolution.name);
  }

  void setShadow({
    required SettingsShadow shadow,
  }) {
    _savePresetField(key: SettingsConfig.shadowKey, value: shadow.name);
  }

  void setFpsLimit({
    required SettingsFpsLimit limit,
  }) {
    _savePresetField(key: SettingsConfig.fpsLimitKey, value: limit.name);
  }

  void setGlassBlur({
    required bool enabled,
  }) {
    _savePresetField(key: SettingsConfig.glassBlurKey, value: enabled);
  }

  void setValue({
    required String key,
    required Object value,
  }) {
    _save(settings.value.withValues(values: {key: value}));
  }

  void reset() {
    _save(defaults);
    logService.send('settings_reset');
  }

  void _savePresetField({
    required String key,
    required Object value,
  }) {
    _save(settings.value.withValues(values: {key: value, SettingsConfig.qualityKey: SettingsQuality.custom.name}));
  }

  void _save(SettingsModel next) {
    settings.value = next;
    storageService.write(settings: next);
  }
}
