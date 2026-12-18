import 'package:three_js/three_js.dart' as three;

import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/preload/configs/preload_config.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../models/character_loaded_model.dart';
import '../models/character_skin_model.dart';

class CharacterModelCacheService {
  final PreloadAssetService preloadService;
  final Map<CharacterSkin, CharacterLoadedModel> _templates = {};

  CharacterModelCacheService({
    required this.preloadService,
  });

  int get preparedCount {
    return _templates.length;
  }

  Future<void> prepare({
    required List<CharacterSkin> skins,
    required void Function(int prepared, int total) onProgress,
  }) async {
    int prepared = 0;
    onProgress(prepared, skins.length);
    for (final CharacterSkin skin in skins) {
      await _template(skin: skin);
      await Future<void>.delayed(PreloadConfig.frameGap);
      prepared++;
      onProgress(prepared, skins.length);
    }
  }

  Future<CharacterLoadedModel> instance({
    required CharacterSkin skin,
  }) async {
    final CharacterLoadedModel template = await _template(skin: skin);
    return CharacterLoadedModel(
      scene: _cloneSkinned(source: template.scene, skin: skin),
      clips: template.clips,
    );
  }

  Future<CharacterLoadedModel> _template({
    required CharacterSkin skin,
  }) async {
    final CharacterLoadedModel cached = _templates[skin] ?? CharacterLoadedModel.empty();
    if (!cached.isEmpty) {
      return cached;
    }
    final three.GLTFData? data = await three.GLTFLoader().fromBytes(await preloadService.load(path: skin.assetPath));
    if (data == null) {
      throw NotifierFailure('character_model_missing asset=${skin.assetPath}');
    }
    final CharacterLoadedModel template = CharacterLoadedModel(
      scene: data.scene,
      clips: data.animations ?? [],
    );
    _templates[skin] = template;
    return template;
  }

  three.Object3D _cloneSkinned({
    required three.Object3D source,
    required CharacterSkin skin,
  }) {
    final three.Object3D clone = source.clone(true);
    final Map<three.Object3D, three.Object3D> clones = {};
    final Map<three.Object3D, three.Object3D> sources = {};
    _pair(source: source, clone: clone, clones: clones, sources: sources);
    clone.traverse((three.Object3D node) {
      if (node is! three.SkinnedMesh) {
        return;
      }
      final three.Object3D original = sources[node] ?? node;
      final three.Skeleton? skeleton = original is three.SkinnedMesh ? original.skeleton : null;
      if (skeleton == null) {
        throw NotifierFailure('character_skeleton_missing asset=${skin.assetPath}');
      }
      final List<three.Bone> bones = [
        for (final three.Bone bone in skeleton.bones) clones[bone] is three.Bone ? clones[bone] as three.Bone : bone,
      ];
      final three.Skeleton copy = three.Skeleton(bones, [
        for (final three.Matrix4 inverse in skeleton.boneInverses) inverse.clone(),
      ]);
      node.bind(copy, (original as three.SkinnedMesh).bindMatrix);
    });
    return clone;
  }

  void _pair({
    required three.Object3D source,
    required three.Object3D clone,
    required Map<three.Object3D, three.Object3D> clones,
    required Map<three.Object3D, three.Object3D> sources,
  }) {
    clones[source] = clone;
    sources[clone] = source;
    for (int index = 0; index < source.children.length && index < clone.children.length; index++) {
      _pair(source: source.children[index], clone: clone.children[index], clones: clones, sources: sources);
    }
  }
}
