import 'dart:typed_data';

import 'package:three_js/three_js.dart' as three;

import '../configs/render_config.dart';
import 'render_toon_gradient_service.dart';

class RenderMaterialService {
  final RenderToonGradientService gradientService;
  final Map<int, three.MeshToonMaterial> _toonMaterials = {};
  final List<three.MeshToonMaterial> _texturedMaterials = [];
  final List<three.MeshStandardMaterial> _standardMaterials = [];
  final List<three.MeshStandardMaterial> _sharedMapMaterials = [];
  late final three.DataTexture _gradientMap = _buildGradientMap();
  late final three.MeshBasicMaterial _invertedHullOutline = three.MeshBasicMaterial({
    three.MaterialProperty.color: RenderConfig.outline,
    three.MaterialProperty.side: three.BackSide,
  });
  late final three.MeshBasicMaterial _shellOutline = three.MeshBasicMaterial({
    three.MaterialProperty.color: RenderConfig.outline,
  });

  RenderMaterialService({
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

  three.MeshToonMaterial toonTexture({
    required three.Texture map,
  }) {
    map.colorSpace = three.LinearSRGBColorSpace;
    map.needsUpdate = true;
    final three.MeshToonMaterial material = three.MeshToonMaterial({
      three.MaterialProperty.color: RenderConfig.textureTint,
    });
    material.map = map;
    material.alphaTest = RenderConfig.textureAlphaTest;
    material.gradientMap = _gradientMap;
    _texturedMaterials.add(material);
    return material;
  }

  three.MeshStandardMaterial textured({
    required three.Texture map,
    required double roughness,
    required double metalness,
    required bool ownsMap,
  }) {
    map.colorSpace = three.LinearSRGBColorSpace;
    map.needsUpdate = true;
    final three.MeshStandardMaterial material = three.MeshStandardMaterial({
      three.MaterialProperty.color: RenderConfig.textureTint,
      three.MaterialProperty.roughness: roughness,
      three.MaterialProperty.metalness: metalness,
    });
    material.map = map;
    if (ownsMap) {
      _standardMaterials.add(material);
    } else {
      _sharedMapMaterials.add(material);
    }
    return material;
  }

  three.MeshBasicMaterial invertedHullOutline() {
    return _invertedHullOutline;
  }

  three.MeshBasicMaterial shellOutline() {
    return _shellOutline;
  }

  int get materialCount {
    return _toonMaterials.length +
        _texturedMaterials.length +
        _standardMaterials.length +
        _sharedMapMaterials.length +
        2;
  }

  void dispose() {
    for (final three.MeshToonMaterial material in _toonMaterials.values) {
      material.dispose();
    }
    _toonMaterials.clear();
    for (final three.MeshToonMaterial material in _texturedMaterials) {
      material.map?.dispose();
      material.dispose();
    }
    _texturedMaterials.clear();
    for (final three.MeshStandardMaterial material in _standardMaterials) {
      material.map?.dispose();
      material.dispose();
    }
    _standardMaterials.clear();
    for (final three.MeshStandardMaterial material in _sharedMapMaterials) {
      material.dispose();
    }
    _sharedMapMaterials.clear();
    _gradientMap.dispose();
    _invertedHullOutline.dispose();
    _shellOutline.dispose();
  }

  three.DataTexture _buildGradientMap() {
    final Uint8List texels = gradientService.buildTexels(
      steps: RenderConfig.toonGradientSteps,
    );
    final three.DataTexture texture = three.DataTexture(
      texels,
      RenderConfig.toonGradientSteps.length,
      1,
      three.RGBAFormat,
    );
    texture.minFilter = three.NearestFilter;
    texture.magFilter = three.NearestFilter;
    texture.needsUpdate = true;
    return texture;
  }
}
