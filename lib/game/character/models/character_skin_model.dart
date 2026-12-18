import '../configs/character_texts_config.dart';
import 'character_sex_model.dart';

enum CharacterSkin {
  boy01(CharacterSex.boy, '01', CharacterTextsConfig.boy01, 1.33, 2.13, false),
  boy02(CharacterSex.boy, '02', CharacterTextsConfig.boy02, 1.31, 2.09, false),
  boy03(CharacterSex.boy, '03', CharacterTextsConfig.boy03, 1.30, 2.08, false),
  boy04(CharacterSex.boy, '04', CharacterTextsConfig.boy04, 1.39, 2.21, false),
  boy05(CharacterSex.boy, '05', CharacterTextsConfig.boy05, 1.16, 1.85, false),
  girl01(CharacterSex.girl, '01', CharacterTextsConfig.girl01, 1.29, 1.72, false),
  girl02(CharacterSex.girl, '02', CharacterTextsConfig.girl02, 1.28, 1.69, false);

  final CharacterSex sex;
  final String number;
  final String label;
  final double walkCycleMeters;
  final double runCycleMeters;
  final bool vip;

  const CharacterSkin(this.sex, this.number, this.label, this.walkCycleMeters, this.runCycleMeters, this.vip);

  String get skinId {
    return '${sex.name}_$number';
  }

  String get assetPath {
    return 'assets/characters/${sex.name}/$number.glb';
  }

  String get facePath {
    return 'assets/characters/${sex.name}/${number}_face.png';
  }

  static List<CharacterSkin> ofSex({
    required CharacterSex sex,
  }) {
    return CharacterSkin.values.where((CharacterSkin skin) {
      return skin.sex == sex;
    }).toList();
  }

  static CharacterSkin firstFree({
    required CharacterSex sex,
  }) {
    return ofSex(sex: sex).firstWhere((CharacterSkin skin) {
      return !skin.vip;
    });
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
