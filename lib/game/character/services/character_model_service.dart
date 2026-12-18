import 'package:three_js/three_js.dart' as three;

import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../configs/character_skin_config.dart';
import '../models/character_loaded_model.dart';
import '../models/character_skin_model.dart';

class CharacterModelService {
  final RenderMaterialService materialService;
  final PreloadAssetService preloadService;
  int _meshCount = 0;

  CharacterModelService({
    required this.materialService,
    required this.preloadService,
  });

  int get meshCount {
    return _meshCount;
  }

  Future<CharacterLoadedModel> load({
    required CharacterSkin skin,
  }) async {
    final three.GLTFData? data = await three.GLTFLoader().fromBytes(await preloadService.load(path: skin.assetPath));
    if (data == null) {
      throw NotifierFailure('character_model_missing asset=${skin.assetPath}');
    }
    data.scene.traverse((three.Object3D child) {
      _applySkin(child: child, skin: skin);
    });
    return CharacterLoadedModel(
      scene: data.scene,
      clips: data.animations ?? [],
    );
  }

  void _applySkin({
    required three.Object3D child,
    required CharacterSkin skin,
  }) {
    if (child is! three.Mesh) {
      return;
    }
    final String name = child.material?.name ?? '';
    if (name != CharacterSkinConfig.materialName) {
      throw NotifierFailure('character_unknown_material name=$name asset=${skin.assetPath}');
    }
    final three.Texture? map = child.material?.map;
    if (map == null) {
      throw NotifierFailure('character_skin_texture_missing asset=${skin.assetPath}');
    }
    child.material = materialService.textured(
      map: map,
      roughness: CharacterSkinConfig.roughness,
      metalness: CharacterSkinConfig.metalness,
    );
    child.castShadow = true;
    child.frustumCulled = false;
    _meshCount++;
  }
}
