import 'dart:math' as math;

import '../configs/world_layout_config.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../models/world_prop_model.dart';

class WorldLayoutService {
  List<WorldPropModel> buildProps() {
    final math.Random random = math.Random(WorldLayoutConfig.seed);
    return [
      ..._buildTrees(random: random),
      ..._buildBushes(random: random),
      ..._buildRocks(random: random),
      ..._buildFlowers(random: random),
      ..._buildBenches(),
      ..._buildLamps(),
    ].where(_keepsCameraViewClear).toList();
  }

  List<WorldPropModel> _buildTrees({
    required math.Random random,
  }) {
    const List<WorldPropKind> treeKinds = [
      WorldPropKind.roundTree,
      WorldPropKind.pineTree,
      WorldPropKind.blossomTree,
      WorldPropKind.roundTree,
      WorldPropKind.goldTree,
    ];
    final List<WorldPropModel> trees = [];
    const double step = math.pi * 2 / WorldLayoutConfig.treeCount;
    for (int index = 0; index < WorldLayoutConfig.treeCount; index++) {
      final double angle = index * step + _between(random: random, min: -step / 3, max: step / 3);
      final WorldPropKind kind = treeKinds[index % treeKinds.length];
      trees.add(
        _placeAt(
          kind: kind,
          angle: angle,
          radius: _between(
            random: random,
            min: WorldLayoutConfig.treeMinRadius,
            max: WorldLayoutConfig.treeMaxRadius,
          ),
          scale: _between(
            random: random,
            min: WorldLayoutConfig.treeMinScale,
            max: WorldLayoutConfig.treeMaxScale,
          ),
          rotationY: _between(random: random, min: 0, max: math.pi * 2),
          color: _treeColor(kind: kind, index: index),
        ),
      );
    }
    return trees;
  }

  List<WorldPropModel> _buildBushes({
    required math.Random random,
  }) {
    const double step = math.pi * 2 / WorldLayoutConfig.bushCount;
    return List<WorldPropModel>.generate(WorldLayoutConfig.bushCount, (int index) {
      return _placeAt(
        kind: WorldPropKind.bush,
        angle: index * step + step / 2,
        radius: _between(
          random: random,
          min: WorldLayoutConfig.bushMinRadius,
          max: WorldLayoutConfig.bushMaxRadius,
        ),
        scale: _between(
          random: random,
          min: WorldLayoutConfig.bushMinScale,
          max: WorldLayoutConfig.bushMaxScale,
        ),
        rotationY: _between(random: random, min: 0, max: math.pi * 2),
        color: WorldPaletteConfig.bush,
      );
    });
  }

  List<WorldPropModel> _buildRocks({
    required math.Random random,
  }) {
    const double step = math.pi * 2 / WorldLayoutConfig.rockCount;
    return List<WorldPropModel>.generate(WorldLayoutConfig.rockCount, (int index) {
      return _placeAt(
        kind: WorldPropKind.rock,
        angle: index * step + _between(random: random, min: -step / 4, max: step / 4),
        radius: _between(
          random: random,
          min: WorldLayoutConfig.rockMinRadius,
          max: WorldLayoutConfig.rockMaxRadius,
        ),
        scale: _between(
          random: random,
          min: WorldLayoutConfig.rockMinScale,
          max: WorldLayoutConfig.rockMaxScale,
        ),
        rotationY: _between(random: random, min: 0, max: math.pi * 2),
        color: WorldPaletteConfig.rock,
      );
    });
  }

  List<WorldPropModel> _buildFlowers({
    required math.Random random,
  }) {
    final List<WorldPropModel> flowers = [];
    const double step = math.pi * 2 / WorldLayoutConfig.flowerPatchCount;
    for (int patch = 0; patch < WorldLayoutConfig.flowerPatchCount; patch++) {
      final double patchAngle = patch * step;
      final double patchRadius = _between(
        random: random,
        min: WorldLayoutConfig.flowerPatchMinRadius,
        max: WorldLayoutConfig.flowerPatchMaxRadius,
      );
      final int color = WorldPaletteConfig.flowers[patch % WorldPaletteConfig.flowers.length];
      for (int flower = 0; flower < WorldLayoutConfig.flowersPerPatch; flower++) {
        flowers.add(
          WorldPropModel(
            kind: WorldPropKind.flower,
            x:
                patchRadius * math.cos(patchAngle) +
                _between(
                  random: random,
                  min: -WorldLayoutConfig.flowerPatchSpread,
                  max: WorldLayoutConfig.flowerPatchSpread,
                ),
            z:
                patchRadius * math.sin(patchAngle) +
                _between(
                  random: random,
                  min: -WorldLayoutConfig.flowerPatchSpread,
                  max: WorldLayoutConfig.flowerPatchSpread,
                ),
            scale: _between(
              random: random,
              min: WorldLayoutConfig.flowerMinScale,
              max: WorldLayoutConfig.flowerMaxScale,
            ),
            rotationY: _between(random: random, min: 0, max: math.pi * 2),
            color: color,
          ),
        );
      }
    }
    return flowers;
  }

  List<WorldPropModel> _buildBenches() {
    return WorldLayoutConfig.benchAngles.map((double angle) {
      return _placeAt(
        kind: WorldPropKind.bench,
        angle: angle,
        radius: WorldLayoutConfig.benchRadius,
        scale: 1,
        rotationY: facingCenter(angle: angle),
        color: WorldPaletteConfig.wood,
      );
    }).toList();
  }

  List<WorldPropModel> _buildLamps() {
    return WorldLayoutConfig.lampAngles.map((double angle) {
      return _placeAt(
        kind: WorldPropKind.lamp,
        angle: angle,
        radius: WorldLayoutConfig.lampRadius,
        scale: 1,
        rotationY: 0,
        color: WorldPaletteConfig.lampMetal,
      );
    }).toList();
  }

  bool _keepsCameraViewClear(WorldPropModel prop) {
    if (prop.kind == WorldPropKind.rock) {
      return true;
    }
    return !isInsideCameraCorridor(angle: math.atan2(prop.z, prop.x));
  }

  bool isInsideCameraCorridor({
    required double angle,
  }) {
    final double difference = math.atan2(
      math.sin(angle - WorldSceneConfig.avatarAngle),
      math.cos(angle - WorldSceneConfig.avatarAngle),
    );
    return difference.abs() < WorldLayoutConfig.cameraCorridorHalfAngle;
  }

  double facingCenter({
    required double angle,
  }) {
    return math.atan2(-math.cos(angle), -math.sin(angle));
  }

  WorldPropModel _placeAt({
    required WorldPropKind kind,
    required double angle,
    required double radius,
    required double scale,
    required double rotationY,
    required int color,
  }) {
    return WorldPropModel(
      kind: kind,
      x: radius * math.cos(angle),
      z: radius * math.sin(angle),
      scale: scale,
      rotationY: rotationY,
      color: color,
    );
  }

  int _treeColor({
    required WorldPropKind kind,
    required int index,
  }) {
    if (kind == WorldPropKind.blossomTree) {
      return WorldPaletteConfig.leafPink;
    }
    if (kind == WorldPropKind.goldTree) {
      return WorldPaletteConfig.leafGold;
    }
    if (kind == WorldPropKind.pineTree) {
      return WorldPaletteConfig.pine;
    }
    return WorldPaletteConfig.roundTreeLeaves[index % WorldPaletteConfig.roundTreeLeaves.length];
  }

  double _between({
    required math.Random random,
    required double min,
    required double max,
  }) {
    return min + random.nextDouble() * (max - min);
  }
}
