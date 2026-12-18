import '../configs/character_texts_config.dart';
import 'character_sex_model.dart';

enum CharacterSkin {
  boy01(CharacterSex.boy, '01', CharacterTextsConfig.boy01, 1.33, 2.13),
  boy02(CharacterSex.boy, '02', CharacterTextsConfig.boy02, 1.31, 2.09),
  boy03(CharacterSex.boy, '03', CharacterTextsConfig.boy03, 1.30, 2.08),
  boy04(CharacterSex.boy, '04', CharacterTextsConfig.boy04, 1.39, 2.21),
  boy05(CharacterSex.boy, '05', CharacterTextsConfig.boy05, 1.16, 1.85),
  girl01(CharacterSex.girl, '01', CharacterTextsConfig.girl01, 1.29, 1.72),
  girl02(CharacterSex.girl, '02', CharacterTextsConfig.girl02, 1.28, 1.69);

  final CharacterSex sex;
  final String number;
  final String label;
  final double walkCycleMeters;
  final double runCycleMeters;

  const CharacterSkin(this.sex, this.number, this.label, this.walkCycleMeters, this.runCycleMeters);

  String get skinId {
    return '${sex.name}_$number';
  }

  String get assetPath {
    return 'assets/characters/${sex.name}/$number.glb';
  }

  String get portraitPath {
    return 'assets/characters/${sex.name}/${number}_portrait.png';
  }

  static List<CharacterSkin> ofSex({
    required CharacterSex sex,
  }) {
    return CharacterSkin.values.where((CharacterSkin skin) {
      return skin.sex == sex;
    }).toList();
  }

  static CharacterSkin fromId({
    required String skinId,
  }) {
    return CharacterSkin.values.firstWhere(
      (CharacterSkin skin) {
        return skin.skinId == skinId;
      },
      orElse: () {
        return CharacterSkin.boy01;
      },
    );
  }
}
