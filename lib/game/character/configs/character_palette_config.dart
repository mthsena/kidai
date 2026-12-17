import '../../../core/theme/configs/theme_palette_config.dart';
import '../models/character_body_model.dart';
import '../models/character_material_slot_model.dart';

abstract final class CharacterPaletteConfig {
  static const int skinLight = 0xF2C29B;
  static const int skinBrown = 0xC98B62;
  static const int hairBrown = 0x8A5530;
  static const int hairDark = 0x3B2420;
  static const int iris = 0x5A3422;
  static const int pupil = 0x22181F;
  static const int ink = 0x2E2430;
  static const int denim = 0x5B78B0;
  static const int denimLight = 0x8BA4D0;
  static const int charcoal = 0x4E4A57;
  static const int charcoalDeep = 0x3F3B47;

  static int colorOf({
    required CharacterBody body,
    required CharacterMaterialSlot slot,
  }) {
    switch (slot) {
      case CharacterMaterialSlot.skin:
        return body == CharacterBody.male ? skinLight : skinBrown;
      case CharacterMaterialSlot.hair:
        return body == CharacterBody.male ? hairBrown : hairDark;
      case CharacterMaterialSlot.top:
        return body == CharacterBody.male ? ThemePaletteConfig.lagoonLight : ThemePaletteConfig.cream;
      case CharacterMaterialSlot.topTrim:
      case CharacterMaterialSlot.topPrint:
        return body == CharacterBody.male ? ThemePaletteConfig.cream : ThemePaletteConfig.coral;
      case CharacterMaterialSlot.bottom:
        return body == CharacterBody.male ? denim : charcoal;
      case CharacterMaterialSlot.bottomDetail:
        return body == CharacterBody.male ? denimLight : charcoalDeep;
      case CharacterMaterialSlot.sock:
        return body == CharacterBody.male ? ThemePaletteConfig.cream : ThemePaletteConfig.coral;
      case CharacterMaterialSlot.shoe:
        return ThemePaletteConfig.coral;
      case CharacterMaterialSlot.shoeSole:
      case CharacterMaterialSlot.shoeDetail:
        return ThemePaletteConfig.cream;
      case CharacterMaterialSlot.face:
      case CharacterMaterialSlot.eyeWhite:
      case CharacterMaterialSlot.eyeHighlight:
        return ThemePaletteConfig.white;
      case CharacterMaterialSlot.iris:
        return iris;
      case CharacterMaterialSlot.pupil:
        return pupil;
      case CharacterMaterialSlot.ink:
        return ink;
      case CharacterMaterialSlot.outline:
        return ThemePaletteConfig.ink;
    }
  }
}
