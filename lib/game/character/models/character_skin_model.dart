import '../configs/character_texts_config.dart';

enum CharacterSkin {
  boy01('boy_01', CharacterTextsConfig.boy01, 1.33, 2.13),
  girl01('girl_01', CharacterTextsConfig.girl01, 1.29, 1.72);

  final String skinId;
  final String label;
  final double walkCycleMeters;
  final double runCycleMeters;

  const CharacterSkin(this.skinId, this.label, this.walkCycleMeters, this.runCycleMeters);

  String get assetPath {
    return 'assets/characters/skins/$skinId.glb';
  }
}
