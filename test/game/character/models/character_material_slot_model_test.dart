import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/core/notifier/failures/notifier_failure.dart';
import 'package:kidai/game/character/models/character_body_model.dart';
import 'package:kidai/game/character/models/character_material_slot_model.dart';

void main() {
  test('resolve todo nome de material exportado', () {
    for (final CharacterMaterialSlot slot in CharacterMaterialSlot.values) {
      expect(CharacterMaterialSlot.fromMaterialName(slot.materialName), slot);
    }
  });

  test('rejeita nome de material desconhecido', () {
    expect(
      () {
        CharacterMaterialSlot.fromMaterialName('metal');
      },
      throwsA(isA<NotifierFailure>()),
    );
  });

  test('todo material exportado pelo Blender tem slot no app', () {
    final String glb = File(CharacterBody.male.assetPath).readAsStringSync(encoding: latin1);
    final String header = glb.substring(20, glb.indexOf('"buffers"'));
    final Iterable<RegExpMatch> names = RegExp(r'"materials":\[(.*?)\],"meshes"').allMatches(header);
    expect(names, isNotEmpty);
    for (final RegExpMatch match in RegExp(r'"name":"([a-z_]+)"').allMatches(names.first.group(1)!)) {
      expect(CharacterMaterialSlot.fromMaterialName(match.group(1)!), isA<CharacterMaterialSlot>());
    }
  });

  test('todo corpo aponta para um glb existente', () {
    for (final CharacterBody body in CharacterBody.values) {
      expect(File(body.assetPath).existsSync(), isTrue);
    }
  });
}
