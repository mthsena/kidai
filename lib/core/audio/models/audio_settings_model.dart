import '../configs/audio_config.dart';

class AudioSettingsModel {
  final double master;
  final double music;
  final double effects;
  final double ambience;

  const AudioSettingsModel({
    required this.master,
    required this.music,
    required this.effects,
    required this.ambience,
  });

  static const AudioSettingsModel defaults = AudioSettingsModel(
    master: AudioConfig.defaultMaster,
    music: AudioConfig.defaultMusic,
    effects: AudioConfig.defaultEffects,
    ambience: AudioConfig.defaultAmbience,
  );

  factory AudioSettingsModel.fromMap(Map<String, dynamic> map) {
    return AudioSettingsModel(
      master: _volume(map['master'], AudioConfig.defaultMaster),
      music: _volume(map['music'], AudioConfig.defaultMusic),
      effects: _volume(map['effects'], AudioConfig.defaultEffects),
      ambience: _volume(map['ambience'], AudioConfig.defaultAmbience),
    );
  }

  static double _volume(Object? value, double fallback) {
    if (value is num) {
      return value.toDouble().clamp(0, 1);
    }
    return fallback;
  }

  Map<String, dynamic> toMap() {
    return {
      'master': master,
      'music': music,
      'effects': effects,
      'ambience': ambience,
    };
  }

  AudioSettingsModel copyWith({
    required double master,
    required double music,
    required double effects,
    required double ambience,
  }) {
    return AudioSettingsModel(
      master: master.clamp(0, 1),
      music: music.clamp(0, 1),
      effects: effects.clamp(0, 1),
      ambience: ambience.clamp(0, 1),
    );
  }

  double get finalMusic {
    return master * music;
  }

  double get finalEffects {
    return master * effects;
  }

  double get finalAmbience {
    return master * ambience * AudioConfig.ambienceGain;
  }
}
