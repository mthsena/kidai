import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/configs/world_layout_config.dart';
import 'package:skooland/game/world/configs/world_scene_config.dart';
import 'package:skooland/game/world/models/world_prop_model.dart';
import 'package:skooland/game/world/services/world_layout_service.dart';

void main() {
  final WorldLayoutService service = WorldLayoutService();
  final List<WorldPropModel> props = service.buildProps();
  const double groundMargin = 1.5;
  const double pathClearance = 0.3;
  const double tolerance = 1e-9;

  double radiusOf(WorldPropModel prop) {
    return math.sqrt(prop.x * prop.x + prop.z * prop.z);
  }

  List<WorldPropModel> propsOf(WorldPropKind kind) {
    return props.where((WorldPropModel prop) {
      return prop.kind == kind;
    }).toList();
  }

  test('gera sempre o mesmo layout para a mesma semente', () {
    expect(service.buildProps(), props);
  });

  test('gera a quantidade configurada de cada tipo de objeto', () {
    expect(propsOf(WorldPropKind.bush).length, inInclusiveRange(1, WorldLayoutConfig.bushCount));
    expect(propsOf(WorldPropKind.rock).length, WorldLayoutConfig.rockCount);
    expect(
      propsOf(WorldPropKind.flower).length,
      inInclusiveRange(1, WorldLayoutConfig.flowerPatchCount * WorldLayoutConfig.flowersPerPatch),
    );
    expect(propsOf(WorldPropKind.bench).length, WorldLayoutConfig.benchAngles.length);
    expect(propsOf(WorldPropKind.lamp).length, WorldLayoutConfig.lampAngles.length);
    final int treeCount = props.where((WorldPropModel prop) {
      return prop.kind.isTree;
    }).length;
    expect(treeCount, greaterThan(0));
    expect(treeCount, lessThanOrEqualTo(WorldLayoutConfig.treeCount));
  });

  test('mantém todos os objetos dentro do terreno', () {
    for (final WorldPropModel prop in props) {
      expect(radiusOf(prop), lessThan(WorldSceneConfig.groundRadius - groundMargin));
    }
  });

  test('mantém o caminho e o lago livres, exceto pelas pedras da margem', () {
    for (final WorldPropModel prop in props) {
      if (prop.kind == WorldPropKind.rock) {
        expect(radiusOf(prop), greaterThan(WorldSceneConfig.pondRadius));
        expect(radiusOf(prop), lessThan(WorldSceneConfig.pathInnerRadius));
        continue;
      }
      expect(radiusOf(prop), greaterThan(WorldSceneConfig.pathOuterRadius + pathClearance));
    }
  });

  test('mantém livre o corredor de visão da câmera atrás do avatar, exceto pelas pedras do lago', () {
    for (final WorldPropModel prop in props.where((WorldPropModel prop) {
      return prop.kind != WorldPropKind.rock;
    })) {
      expect(service.isInsideCameraCorridor(angle: math.atan2(prop.z, prop.x)), isFalse);
    }
  });

  test('vira os bancos para o centro da praça', () {
    for (final WorldPropModel bench in propsOf(WorldPropKind.bench)) {
      final double radius = radiusOf(bench);
      expect(math.sin(bench.rotationY), closeTo(-bench.x / radius, tolerance));
      expect(math.cos(bench.rotationY), closeTo(-bench.z / radius, tolerance));
    }
  });

  test('reconhece o corredor de visão em torno do ângulo do avatar', () {
    expect(service.isInsideCameraCorridor(angle: WorldSceneConfig.avatarAngle), isTrue);
    expect(service.isInsideCameraCorridor(angle: WorldSceneConfig.avatarAngle + math.pi), isFalse);
  });
}
