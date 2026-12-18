import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../../../core/render/services/render_material_service.dart';
import '../configs/world_avatar_config.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../configs/world_shape_config.dart';
import '../models/world_prop_model.dart';
import '../models/world_shape_part_model.dart';

class WorldPropBuilderService {
  final RenderMaterialService materialService;
  late final three.BufferGeometry _sphere = three.SphereGeometry(
    1,
    WorldShapeConfig.sphereWidthSegments,
    WorldShapeConfig.sphereHeightSegments,
  );
  late final three.BufferGeometry _cylinder = three.CylinderGeometry(
    1,
    1,
    1,
    WorldShapeConfig.radialSegments,
  );
  late final three.BufferGeometry _taperedCylinder = three.CylinderGeometry(
    WorldShapeConfig.taperedTopRatio,
    1,
    1,
    WorldShapeConfig.radialSegments,
  );
  late final three.BufferGeometry _cone = three.ConeGeometry(
    1,
    1,
    WorldShapeConfig.radialSegments,
  );
  late final three.BufferGeometry _box = three.RoundedBoxGeometry();
  late final three.BufferGeometry _dodecahedron = three.DodecahedronGeometry();
  final List<three.BufferGeometry> _groundGeometries = [];
  int _meshCount = 0;

  WorldPropBuilderService({
    required this.materialService,
  });

  int get meshCount {
    return _meshCount;
  }

  three.Object3D buildGround() {
    final three.Group ground = three.Group();
    final three.Mesh grass = _register(
      geometry: three.CylinderGeometry(
        WorldSceneConfig.groundRadius,
        WorldSceneConfig.groundRadius,
        WorldSceneConfig.groundThickness,
        WorldSceneConfig.groundSegments,
      ),
      color: WorldPaletteConfig.grass,
    );
    grass.position.y = -WorldSceneConfig.groundThickness / 2;
    grass.receiveShadow = true;
    ground.add(grass);
    ground.add(
      _flat(
        geometry: three.RingGeometry(
          WorldSceneConfig.pathInnerRadius,
          WorldSceneConfig.pathOuterRadius,
          WorldSceneConfig.groundSegments,
        ),
        color: WorldPaletteConfig.path,
        height: WorldSceneConfig.pathHeight,
      ),
    );
    ground.add(
      _flat(
        geometry: three.CircleGeometry(
          radius: WorldSceneConfig.pondRadius,
          segments: WorldSceneConfig.groundSegments,
        ),
        color: WorldPaletteConfig.water,
        height: WorldSceneConfig.pondHeight,
      ),
    );
    return ground;
  }

  three.Object3D buildProp({
    required WorldPropModel prop,
  }) {
    return _assemble(
      parts: WorldShapeConfig.partsOf(kind: prop.kind),
      tint: prop.color,
      x: prop.x,
      z: prop.z,
      scale: prop.scale,
      rotationY: prop.rotationY,
    );
  }

  three.Mesh buildTapMarker() {
    final three.Mesh marker = _flat(
      geometry: three.RingGeometry(
        WorldAvatarConfig.markerInnerRadius,
        WorldAvatarConfig.markerOuterRadius,
        WorldSceneConfig.groundSegments,
      ),
      color: WorldPaletteConfig.tapMarker,
      height: WorldAvatarConfig.markerHeight,
    );
    marker.visible = false;
    return marker;
  }

  void dispose() {
    for (final three.BufferGeometry geometry in [
      _sphere,
      _cylinder,
      _taperedCylinder,
      _cone,
      _box,
      _dodecahedron,
    ]) {
      geometry.dispose();
    }
    for (final three.BufferGeometry geometry in _groundGeometries) {
      geometry.dispose();
    }
    _groundGeometries.clear();
  }

  three.Group _assemble({
    required List<WorldShapePartModel> parts,
    required int tint,
    required double x,
    required double z,
    required double scale,
    required double rotationY,
  }) {
    final three.Group group = three.Group();
    for (final WorldShapePartModel part in parts) {
      final three.BufferGeometry geometry = _geometryOf(shape: part.shape);
      group.add(_buildPart(part: part, geometry: geometry, tint: tint));
      group.add(_buildOutline(part: part, geometry: geometry));
    }
    group.position.setValues(x, 0, z);
    group.scale.setValues(scale, scale, scale);
    group.rotation.y = rotationY;
    return group;
  }

  three.Mesh _buildPart({
    required WorldShapePartModel part,
    required three.BufferGeometry geometry,
    required int tint,
  }) {
    final three.Mesh mesh = three.Mesh(
      geometry,
      materialService.toon(color: part.tintedByProp ? tint : part.color),
    );
    mesh.position.setValues(part.x, part.y, part.z);
    mesh.scale.setValues(part.scaleX, part.scaleY, part.scaleZ);
    mesh.rotation.z = part.rotationZ;
    mesh.castShadow = true;
    _meshCount++;
    return mesh;
  }

  three.Mesh _buildOutline({
    required WorldShapePartModel part,
    required three.BufferGeometry geometry,
  }) {
    final double thickness = math.min(
      WorldSceneConfig.outlineThickness,
      math.min(part.scaleX, math.min(part.scaleY, part.scaleZ)) * WorldSceneConfig.outlineMaxRatio,
    );
    final three.Mesh outline = three.Mesh(geometry, materialService.invertedHullOutline());
    outline.position.setValues(part.x, part.y, part.z);
    outline.scale.setValues(part.scaleX + thickness, part.scaleY + thickness, part.scaleZ + thickness);
    outline.rotation.z = part.rotationZ;
    _meshCount++;
    return outline;
  }

  three.Mesh _flat({
    required three.BufferGeometry geometry,
    required int color,
    required double height,
  }) {
    final three.Mesh mesh = _register(geometry: geometry, color: color);
    mesh.rotation.x = -math.pi / 2;
    mesh.position.y = height;
    mesh.receiveShadow = true;
    return mesh;
  }

  three.Mesh _register({
    required three.BufferGeometry geometry,
    required int color,
  }) {
    _groundGeometries.add(geometry);
    _meshCount++;
    return three.Mesh(geometry, materialService.toon(color: color));
  }

  three.BufferGeometry _geometryOf({
    required WorldShapeKind shape,
  }) {
    switch (shape) {
      case WorldShapeKind.sphere:
        return _sphere;
      case WorldShapeKind.cylinder:
        return _cylinder;
      case WorldShapeKind.taperedCylinder:
        return _taperedCylinder;
      case WorldShapeKind.cone:
        return _cone;
      case WorldShapeKind.box:
        return _box;
      case WorldShapeKind.dodecahedron:
        return _dodecahedron;
    }
  }
}
