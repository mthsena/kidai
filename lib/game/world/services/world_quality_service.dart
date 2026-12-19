import '../../../core/settings/configs/settings_config.dart';

class WorldQualityService {
  double _warmup = SettingsConfig.autoWarmupSeconds;
  double _time = 0;
  int _frames = 0;

  void reset() {
    _warmup = SettingsConfig.autoWarmupSeconds;
    _time = 0;
    _frames = 0;
  }

  bool shouldStepDown({
    required double frameSeconds,
    required int limitFps,
  }) {
    if (_warmup > 0) {
      _warmup -= frameSeconds;
      return false;
    }
    _time += frameSeconds;
    _frames++;
    if (_time < SettingsConfig.autoWindowSeconds) {
      return false;
    }
    final double fps = _frames / _time;
    final int target = limitFps > 0 ? limitFps : SettingsConfig.autoUnlimitedTargetFps;
    final bool slow = fps < target * SettingsConfig.autoMinRatio;
    _time = 0;
    _frames = 0;
    if (slow) {
      _warmup = SettingsConfig.autoWarmupSeconds;
    }
    return slow;
  }
}
