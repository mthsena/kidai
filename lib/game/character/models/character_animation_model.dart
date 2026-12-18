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

  static const List<CharacterAnimation> emotes = [
    wave,
    dance,
    yes,
    no,
  ];

  final String clipName;
  final String label;
  final bool loops;

  const CharacterAnimation(this.clipName, this.label, this.loops);

  bool get isGesture {
    switch (this) {
      case CharacterAnimation.wave:
      case CharacterAnimation.dance:
      case CharacterAnimation.yes:
      case CharacterAnimation.no:
        return true;
      case CharacterAnimation.idle:
      case CharacterAnimation.walk:
      case CharacterAnimation.run:
      case CharacterAnimation.jump:
        return false;
    }
  }

  bool get isAction {
    return isGesture || this == CharacterAnimation.jump;
  }
}
