import 'package:three_js/three_js.dart' as three;

import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/render/services/render_material_service.dart';
import '../configs/character_palette_config.dart';
import '../models/character_body_model.dart';
import '../models/character_material_slot_model.dart';

class CharacterModelService {
  final RenderMaterialService materialService;
  int _meshCount = 0;

  CharacterModelService({
    required this.materialService,
  });

  int get meshCount {
    return _meshCount;
  }

  Future<three.Object3D> load({
    required CharacterBody body,
  }) async {
    final three.GLTFData? data = await three.GLTFLoader().fromAsset(body.assetPath);
    if (data == null) {
      throw NotifierFailure('character_model_missing asset=${body.assetPath}');
    }
    data.scene.traverse((three.Object3D child) {
      _applyToon(child: child, body: body);
    });
    return data.scene;
  }

  void _applyToon({
    required three.Object3D child,
    required CharacterBody body,
  }) {
    if (child is! three.Mesh) {
      return;
    }
    final CharacterMaterialSlot slot = CharacterMaterialSlot.fromMaterialName(child.material?.name ?? '');
    _meshCount++;
    if (slot == CharacterMaterialSlot.outline) {
      child.material = materialService.shellOutline();
      return;
    }
    if (slot == CharacterMaterialSlot.face) {
      final three.Texture? map = child.material?.map;
      if (map == null) {
        throw NotifierFailure('character_face_texture_missing asset=${body.assetPath}');
      }
      child.material = materialService.toonTexture(map: map);
      return;
    }
    child.material = materialService.toon(
      color: CharacterPaletteConfig.colorOf(body: body, slot: slot),
    );
    child.castShadow = true;
  }
}
