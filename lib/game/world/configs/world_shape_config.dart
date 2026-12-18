import '../models/world_prop_model.dart';
import '../models/world_shape_part_model.dart';
import 'world_palette_config.dart';

abstract final class WorldShapeConfig {
  static const int sphereWidthSegments = 32;
  static const int sphereHeightSegments = 20;
  static const int radialSegments = 20;
  static const double taperedTopRatio = 0.7;
  static const List<WorldShapePartModel> roundTree = [
    WorldShapePartModel(
      shape: WorldShapeKind.taperedCylinder,
      color: WorldPaletteConfig.trunk,
      tintedByProp: false,
      x: 0,
      y: 0.8,
      z: 0,
      scaleX: 0.24,
      scaleY: 1.6,
      scaleZ: 0.24,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.leafGreen,
      tintedByProp: true,
      x: 0,
      y: 2.3,
      z: 0,
      scaleX: 1.1,
      scaleY: 1,
      scaleZ: 1.1,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.leafGreen,
      tintedByProp: true,
      x: 0.75,
      y: 2,
      z: 0.2,
      scaleX: 0.8,
      scaleY: 0.72,
      scaleZ: 0.8,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.leafGreen,
      tintedByProp: true,
      x: -0.65,
      y: 2.05,
      z: -0.3,
      scaleX: 0.78,
      scaleY: 0.7,
      scaleZ: 0.78,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.leafGreen,
      tintedByProp: true,
      x: 0.1,
      y: 2.95,
      z: 0.05,
      scaleX: 0.7,
      scaleY: 0.65,
      scaleZ: 0.7,
      rotationZ: 0,
    ),
  ];
  static const List<WorldShapePartModel> pineTree = [
    WorldShapePartModel(
      shape: WorldShapeKind.taperedCylinder,
      color: WorldPaletteConfig.trunk,
      tintedByProp: false,
      x: 0,
      y: 0.5,
      z: 0,
      scaleX: 0.2,
      scaleY: 1,
      scaleZ: 0.2,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.cone,
      color: WorldPaletteConfig.pine,
      tintedByProp: true,
      x: 0,
      y: 1.6,
      z: 0,
      scaleX: 1.2,
      scaleY: 1.6,
      scaleZ: 1.2,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.cone,
      color: WorldPaletteConfig.pine,
      tintedByProp: true,
      x: 0,
      y: 2.4,
      z: 0,
      scaleX: 0.95,
      scaleY: 1.4,
      scaleZ: 0.95,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.cone,
      color: WorldPaletteConfig.pine,
      tintedByProp: true,
      x: 0,
      y: 3.1,
      z: 0,
      scaleX: 0.65,
      scaleY: 1.2,
      scaleZ: 0.65,
      rotationZ: 0,
    ),
  ];
  static const List<WorldShapePartModel> bush = [
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.bush,
      tintedByProp: true,
      x: 0,
      y: 0.35,
      z: 0,
      scaleX: 0.6,
      scaleY: 0.5,
      scaleZ: 0.6,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.bush,
      tintedByProp: true,
      x: 0.45,
      y: 0.28,
      z: 0.15,
      scaleX: 0.42,
      scaleY: 0.36,
      scaleZ: 0.42,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.bush,
      tintedByProp: true,
      x: -0.4,
      y: 0.3,
      z: -0.1,
      scaleX: 0.45,
      scaleY: 0.38,
      scaleZ: 0.45,
      rotationZ: 0,
    ),
  ];
  static const List<WorldShapePartModel> rock = [
    WorldShapePartModel(
      shape: WorldShapeKind.dodecahedron,
      color: WorldPaletteConfig.rock,
      tintedByProp: true,
      x: 0,
      y: 0.3,
      z: 0,
      scaleX: 1,
      scaleY: 0.65,
      scaleZ: 0.85,
      rotationZ: 0,
    ),
  ];
  static const List<WorldShapePartModel> flower = [
    WorldShapePartModel(
      shape: WorldShapeKind.cylinder,
      color: WorldPaletteConfig.stem,
      tintedByProp: false,
      x: 0,
      y: 0.175,
      z: 0,
      scaleX: 0.025,
      scaleY: 0.35,
      scaleZ: 0.025,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.flowerRed,
      tintedByProp: true,
      x: 0,
      y: 0.38,
      z: 0,
      scaleX: 0.1,
      scaleY: 0.08,
      scaleZ: 0.1,
      rotationZ: 0,
    ),
  ];
  static const List<WorldShapePartModel> bench = [
    WorldShapePartModel(
      shape: WorldShapeKind.box,
      color: WorldPaletteConfig.wood,
      tintedByProp: true,
      x: 0,
      y: 0.45,
      z: 0,
      scaleX: 1.6,
      scaleY: 0.12,
      scaleZ: 0.5,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.box,
      color: WorldPaletteConfig.wood,
      tintedByProp: true,
      x: 0,
      y: 0.82,
      z: -0.22,
      scaleX: 1.6,
      scaleY: 0.4,
      scaleZ: 0.1,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.box,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: false,
      x: -0.7,
      y: 0.2,
      z: -0.18,
      scaleX: 0.08,
      scaleY: 0.4,
      scaleZ: 0.08,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.box,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: false,
      x: -0.7,
      y: 0.2,
      z: 0.18,
      scaleX: 0.08,
      scaleY: 0.4,
      scaleZ: 0.08,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.box,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: false,
      x: 0.7,
      y: 0.2,
      z: -0.18,
      scaleX: 0.08,
      scaleY: 0.4,
      scaleZ: 0.08,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.box,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: false,
      x: 0.7,
      y: 0.2,
      z: 0.18,
      scaleX: 0.08,
      scaleY: 0.4,
      scaleZ: 0.08,
      rotationZ: 0,
    ),
  ];
  static const List<WorldShapePartModel> lamp = [
    WorldShapePartModel(
      shape: WorldShapeKind.cylinder,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: true,
      x: 0,
      y: 0.1,
      z: 0,
      scaleX: 0.22,
      scaleY: 0.2,
      scaleZ: 0.22,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.cylinder,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: true,
      x: 0,
      y: 1.25,
      z: 0,
      scaleX: 0.07,
      scaleY: 2.3,
      scaleZ: 0.07,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.sphere,
      color: WorldPaletteConfig.lampGlow,
      tintedByProp: false,
      x: 0,
      y: 2.5,
      z: 0,
      scaleX: 0.22,
      scaleY: 0.22,
      scaleZ: 0.22,
      rotationZ: 0,
    ),
    WorldShapePartModel(
      shape: WorldShapeKind.cone,
      color: WorldPaletteConfig.lampMetal,
      tintedByProp: true,
      x: 0,
      y: 2.72,
      z: 0,
      scaleX: 0.26,
      scaleY: 0.16,
      scaleZ: 0.26,
      rotationZ: 0,
    ),
  ];
  static List<WorldShapePartModel> partsOf({
    required WorldPropKind kind,
  }) {
    switch (kind) {
      case WorldPropKind.roundTree:
      case WorldPropKind.blossomTree:
      case WorldPropKind.goldTree:
        return roundTree;
      case WorldPropKind.pineTree:
        return pineTree;
      case WorldPropKind.bush:
        return bush;
      case WorldPropKind.rock:
        return rock;
      case WorldPropKind.flower:
        return flower;
      case WorldPropKind.bench:
        return bench;
      case WorldPropKind.lamp:
        return lamp;
    }
  }
}
