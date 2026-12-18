import '../configs/character_texts_config.dart';

enum CharacterSkin {
  boy01('boy_01', CharacterTextsConfig.boy01, 1.33, 2.13),
  boy02('boy_02', CharacterTextsConfig.boy02, 1.31, 2.09),
  boy03('boy_03', CharacterTextsConfig.boy03, 1.30, 2.08),
  boy04('boy_04', CharacterTextsConfig.boy04, 1.39, 2.21),
  boy05('boy_05', CharacterTextsConfig.boy05, 1.16, 1.85),
  girl01('girl_01', CharacterTextsConfig.girl01, 1.29, 1.72);

  final String skinId;
  final String label;
  final double walkCycleMeters;
  final double runCycleMeters;

  const CharacterSkin(this.skinId, this.label, this.walkCycleMeters, this.runCycleMeters);

  String get assetPath {
    return 'assets/characters/${skinId.replaceFirst('_', '/')}.glb';
  }
}
