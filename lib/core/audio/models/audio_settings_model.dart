import '../configs/audio_config.dart';

class AudioSettingsModel {
  final double music;
  final double effects;

  const AudioSettingsModel({
    required this.music,
    required this.effects,
  });

  static const AudioSettingsModel defaults = AudioSettingsModel(
    music: AudioConfig.defaultMusic,
    effects: AudioConfig.defaultEffects,
  );

  factory AudioSettingsModel.fromMap(Map<String, dynamic> map) {
    return AudioSettingsModel(
      music: _volume(map['music'], AudioConfig.defaultMusic),
      effects: _volume(map['effects'], AudioConfig.defaultEffects),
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
      'music': music,
      'effects': effects,
    };
  }

  AudioSettingsModel copyWith({
    required double music,
    required double effects,
  }) {
    return AudioSettingsModel(music: music.clamp(0, 1), effects: effects.clamp(0, 1));
  }
}
