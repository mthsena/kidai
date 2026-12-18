import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/preload/services/preload_asset_service.dart';
import 'package:skooland/game/character/models/character_loaded_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';
import 'package:skooland/game/character/services/character_model_cache_service.dart';
import 'package:three_js/three_js.dart' as three;

List<three.SkinnedMesh> skinnedMeshes(three.Object3D root) {
  final List<three.SkinnedMesh> meshes = [];
  root.traverse((three.Object3D node) {
    if (node is three.SkinnedMesh) {
      meshes.add(node);
    }
  });
  return meshes;
}

bool belongsTo(three.Object3D node, three.Object3D root) {
  three.Object3D? current = node;
  while (current != null) {
    if (current == root) {
      return true;
    }
    current = current.parent;
  }
  return false;
}

void main() {
  testWidgets('cada cópia tem esqueleto próprio, com as mesmas animações e texturas do modelo montado', (
    WidgetTester tester,
  ) async {
    final CharacterModelCacheService service = CharacterModelCacheService(preloadService: PreloadAssetService());
    await tester.runAsync(() {
      return service.prepare(skins: const [CharacterSkin.boy01], onProgress: (int prepared, int total) {});
    });
    expect(service.preparedCount, 1);
    late CharacterLoadedModel first;
    late CharacterLoadedModel second;
    await tester.runAsync(() async {
      first = await service.instance(skin: CharacterSkin.boy01);
      second = await service.instance(skin: CharacterSkin.boy01);
    });
    expect(identical(first.scene, second.scene), isFalse);
    expect(identical(first.clips, second.clips), isTrue);
    final List<three.SkinnedMesh> firstMeshes = skinnedMeshes(first.scene);
    final List<three.SkinnedMesh> secondMeshes = skinnedMeshes(second.scene);
    expect(firstMeshes, isNotEmpty);
    for (final three.SkinnedMesh mesh in firstMeshes) {
      for (final three.Bone bone in mesh.skeleton!.bones) {
        expect(belongsTo(bone, first.scene), isTrue);
      }
    }
    expect(identical(firstMeshes.first.skeleton, secondMeshes.first.skeleton), isFalse);
    expect(identical(firstMeshes.first.material?.map, secondMeshes.first.material?.map), isTrue);
  });
}
