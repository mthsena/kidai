import 'dart:math' as math;
import 'dart:typed_data';

import 'package:three_js/three_js.dart' as three;

import '../configs/world_scene_config.dart';

class WorldContactShadowService {
  late final three.DataTexture _texture = _buildTexture();
  late final three.BufferGeometry _geometry = three.CircleGeometry(
    radius: WorldSceneConfig.contactShadowRadius,
    segments: WorldSceneConfig.contactShadowSegments,
  );
  late final three.MeshBasicMaterial _material = _buildMaterial();

  three.Mesh build() {
    final three.Mesh mesh = three.Mesh(_geometry, _material);
    mesh.rotation.x = -math.pi / 2;
    mesh.position.y = WorldSceneConfig.contactShadowHeight;
    mesh.renderOrder = 1;
    return mesh;
  }

  void follow({
    required three.Object3D shadow,
    required double x,
    required double z,
    required double lift,
  }) {
    shadow.position.x = x;
    shadow.position.z = z;
    final double scale = math.max(
      WorldSceneConfig.contactShadowMinScale,
      1 - lift * WorldSceneConfig.contactShadowLiftShrink,
    );
    shadow.scale.setValues(scale, scale, scale);
  }

  void dispose() {
    _geometry.dispose();
    _material.dispose();
    _texture.dispose();
  }

  three.MeshBasicMaterial _buildMaterial() {
    final three.MeshBasicMaterial material = three.MeshBasicMaterial({
      three.MaterialProperty.color: WorldSceneConfig.contactShadowColor,
    });
    material.map = _texture;
    material.transparent = true;
    material.depthWrite = false;
    material.opacity = WorldSceneConfig.contactShadowOpacity;
    return material;
  }

  three.DataTexture _buildTexture() {
    const int size = WorldSceneConfig.contactShadowTextureSize;
    final Uint8List texels = Uint8List(size * size * 4);
    const double center = (size - 1) / 2;
    for (int row = 0; row < size; row++) {
      for (int column = 0; column < size; column++) {
        final double distance = math.sqrt(math.pow(column - center, 2) + math.pow(row - center, 2)) / center;
        final double fade = (1 - distance).clamp(0, 1).toDouble();
        final int offset = (row * size + column) * 4;
        texels[offset] = 255;
        texels[offset + 1] = 255;
        texels[offset + 2] = 255;
        texels[offset + 3] = (fade * fade * (3 - 2 * fade) * 255).round();
      }
    }
    final three.DataTexture texture = three.DataTexture(texels, size, size, three.RGBAFormat);
    texture.minFilter = three.LinearFilter;
    texture.magFilter = three.LinearFilter;
    texture.needsUpdate = true;
    return texture;
  }
}
