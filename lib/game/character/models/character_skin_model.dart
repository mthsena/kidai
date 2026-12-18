import '../configs/character_texts_config.dart';

enum CharacterSkin {
  boy01('boy_01', CharacterTextsConfig.boy01),
  girl01('girl_01', CharacterTextsConfig.girl01);

  final String skinId;
  final String label;

  const CharacterSkin(this.skinId, this.label);

  String get assetPath {
    return 'assets/characters/skins/$skinId.glb';
  }
}
