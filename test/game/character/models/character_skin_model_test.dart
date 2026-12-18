import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/game/character/configs/character_skin_config.dart';
import 'package:kidai/game/character/models/character_skin_model.dart';

void main() {
  test('toda skin aponta para um glb existente', () {
    for (final CharacterSkin skin in CharacterSkin.values) {
      expect(File(skin.assetPath).existsSync(), isTrue);
      expect(RegExp(r'^assets/characters/(boy|girl)/0[1-5]\.glb$').hasMatch(skin.assetPath), isTrue);
    }
  });

  test('ids de skin são únicos e seguem o catálogo', () {
    final Set<String> ids = CharacterSkin.values.map((CharacterSkin skin) {
      return skin.skinId;
    }).toSet();
    expect(ids.length, CharacterSkin.values.length);
    for (final String id in ids) {
      expect(RegExp(r'^(boy|girl)_0[1-5]$').hasMatch(id), isTrue);
    }
  });

  test('toda skin exporta só o material skin com textura e esqueleto', () {
    for (final CharacterSkin skin in CharacterSkin.values) {
      final String glb = File(skin.assetPath).readAsStringSync(encoding: latin1);
      final String header = glb.substring(20, glb.indexOf('"buffers"'));
      final RegExpMatch materials = RegExp(r'"materials":\[(.*?)\],"meshes"').firstMatch(header)!;
      final Iterable<String> names = RegExp(r'"name":"([a-z_]+)"')
          .allMatches(materials.group(1)!)
          .map((RegExpMatch match) {
            return match.group(1)!;
          });
      expect(names, [CharacterSkinConfig.materialName]);
      expect(header.contains('"textures"'), isTrue);
      expect(header.contains('"skins"'), isTrue);
    }
  });
}
