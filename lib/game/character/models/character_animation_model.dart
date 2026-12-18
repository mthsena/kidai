import '../configs/character_texts_config.dart';

enum CharacterAnimation {
  idle('idle', CharacterTextsConfig.idle, true),
  walk('walk', CharacterTextsConfig.walk, true),
  run('run', CharacterTextsConfig.run, true),
  jump('jump', CharacterTextsConfig.jump, false),
  wave('wave', CharacterTextsConfig.wave, false),
  dance('dance', CharacterTextsConfig.dance, true),
  yes('yes', CharacterTextsConfig.yes, false),
  no('no', CharacterTextsConfig.no, false);

  final String clipName;
  final String label;
  final bool loops;

  const CharacterAnimation(this.clipName, this.label, this.loops);
}
