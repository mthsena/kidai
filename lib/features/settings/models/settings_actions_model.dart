import 'package:flutter/foundation.dart';

import '../../../core/audio/models/audio_settings_model.dart';
import '../../../core/settings/models/settings_fps_limit_model.dart';
import '../../../core/settings/models/settings_quality_model.dart';
import '../../../core/settings/models/settings_resolution_model.dart';
import '../../../core/settings/models/settings_shadow_model.dart';

class SettingsActionsModel {
  final ValueChanged<SettingsQuality> onQuality;
  final ValueChanged<SettingsResolution> onResolution;
  final ValueChanged<SettingsShadow> onShadow;
  final ValueChanged<SettingsFpsLimit> onFpsLimit;
  final ValueChanged<bool> onGlassBlur;
  final void Function(String key, Object value) onValue;
  final ValueChanged<AudioSettingsModel> onAudio;
  final ValueChanged<int> onCrowd;
  final VoidCallback onReset;
  final VoidCallback onClose;

  const SettingsActionsModel({
    required this.onQuality,
    required this.onResolution,
    required this.onShadow,
    required this.onFpsLimit,
    required this.onGlassBlur,
    required this.onValue,
    required this.onAudio,
    required this.onCrowd,
    required this.onReset,
    required this.onClose,
  });
}
