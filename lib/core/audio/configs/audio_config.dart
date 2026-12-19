abstract final class AudioConfig {
  static const String prefix = 'assets/audio/';
  static const String storageKey = 'audio_settings';
  static const double defaultMaster = 1;
  static const double defaultMusic = 0.5;
  static const double defaultAmbience = 0.8;
  static const double defaultEffects = 0.8;
  static const double ambienceGain = 0.6;
  static const double stepGain = 0.45;
  static const Duration fadeOut = Duration(milliseconds: 600);
  static const Duration fadeIn = Duration(milliseconds: 900);
  static const int fadeSteps = 15;
  static const int effectVoices = 3;
}
