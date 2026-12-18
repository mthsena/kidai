import '../configs/character_texts_config.dart';

enum CharacterSex {
  boy,
  girl;

  String get label {
    switch (this) {
      case CharacterSex.boy:
        return CharacterTextsConfig.boy;
      case CharacterSex.girl:
        return CharacterTextsConfig.girl;
    }
  }

  static CharacterSex fromName({
    required String name,
  }) {
    return CharacterSex.values.firstWhere(
      (CharacterSex sex) {
        return sex.name == name;
      },
      orElse: () {
        return CharacterSex.boy;
      },
    );
  }
}
