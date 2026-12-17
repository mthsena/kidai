import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/core/render/configs/render_config.dart';
import 'package:kidai/game/character/configs/character_palette_config.dart';
import 'package:kidai/game/character/models/character_body_model.dart';
import 'package:kidai/game/character/models/character_material_slot_model.dart';

void main() {
  test('corpos diferem em pele, cabelo e roupa base', () {
    for (final CharacterMaterialSlot slot in [
      CharacterMaterialSlot.skin,
      CharacterMaterialSlot.hair,
      CharacterMaterialSlot.top,
      CharacterMaterialSlot.bottom,
    ]) {
      expect(
        CharacterPaletteConfig.colorOf(body: CharacterBody.male, slot: slot),
        isNot(CharacterPaletteConfig.colorOf(body: CharacterBody.female, slot: slot)),
      );
    }
  });

  test('contorno igual ao da cena', () {
    for (final CharacterBody body in CharacterBody.values) {
      expect(
        CharacterPaletteConfig.colorOf(body: body, slot: CharacterMaterialSlot.outline),
        RenderConfig.outline,
      );
    }
  });

  test('rosto usa tinta branca para não alterar a textura', () {
    for (final CharacterBody body in CharacterBody.values) {
      expect(
        CharacterPaletteConfig.colorOf(body: body, slot: CharacterMaterialSlot.face),
        RenderConfig.textureTint,
      );
    }
  });
}
