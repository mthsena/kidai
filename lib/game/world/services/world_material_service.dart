import 'dart:typed_data';

import 'package:three_js/three_js.dart' as three;

import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import 'world_toon_gradient_service.dart';

class WorldMaterialService {
  final WorldToonGradientService gradientService;
  final Map<int, three.MeshToonMaterial> _toonMaterials = {};
  late final three.DataTexture _gradientMap = _buildGradientMap();
  late final three.MeshBasicMaterial _outline = three.MeshBasicMaterial({
    three.MaterialProperty.color: WorldPaletteConfig.outline,
    three.MaterialProperty.side: three.BackSide,
  });

  WorldMaterialService({
    required this.gradientService,
  });

  three.MeshToonMaterial toon({
    required int color,
  }) {
    return _toonMaterials.putIfAbsent(color, () {
      final three.MeshToonMaterial material = three.MeshToonMaterial({
        three.MaterialProperty.color: color,
      });
      material.gradientMap = _gradientMap;
      return material;
    });
  }

  three.MeshBasicMaterial outline() {
    return _outline;
  }

  int get materialCount {
    return _toonMaterials.length + 1;
  }

  void dispose() {
    for (final three.MeshToonMaterial material in _toonMaterials.values) {
      material.dispose();
    }
    _toonMaterials.clear();
    _gradientMap.dispose();
    _outline.dispose();
  }

  three.DataTexture _buildGradientMap() {
    final Uint8List texels = gradientService.buildTexels(
      steps: WorldSceneConfig.toonGradientSteps,
    );
    final three.DataTexture texture = three.DataTexture(
      texels,
      WorldSceneConfig.toonGradientSteps.length,
      1,
      three.RGBAFormat,
    );
    texture.minFilter = three.NearestFilter;
    texture.magFilter = three.NearestFilter;
    texture.needsUpdate = true;
    return texture;
  }
}
