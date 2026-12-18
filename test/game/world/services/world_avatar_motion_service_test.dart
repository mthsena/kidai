import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/game/world/configs/world_avatar_config.dart';
import 'package:kidai/game/world/models/world_point_model.dart';
import 'package:kidai/game/world/services/world_avatar_motion_service.dart';

void main() {
  late WorldAvatarMotionService service;

  setUp(() {
    service = WorldAvatarMotionService();
    service.reset(x: 0, z: 8, heading: math.pi);
  });

  void walk({
    required int frames,
    required double directionX,
    required double directionZ,
    required bool running,
  }) {
    for (int frame = 0; frame < frames; frame++) {
      service.step(delta: 1 / 60, directionX: directionX, directionZ: directionZ, running: running);
    }
  }

  test('chega ao destino tocado e para', () {
    service.setTarget(x: 2, z: 9);
    walk(frames: 240, directionX: 0, directionZ: 0, running: false);
    expect(service.x, closeTo(2, WorldAvatarConfig.arriveDistance));
    expect(service.z, closeTo(9, WorldAvatarConfig.arriveDistance));
    expect(service.hasTarget, isFalse);
    expect(service.isMoving, isFalse);
  });

  test('mantém a mesma velocidade em reta e na diagonal', () {
    walk(frames: 60, directionX: 1, directionZ: 0, running: false);
    final double straight = (service.x - 0).abs();
    service.reset(x: 0, z: 8, heading: 0);
    walk(frames: 60, directionX: 0.7, directionZ: 0.7, running: false);
    final double diagonal = math.sqrt(service.x * service.x + (service.z - 8) * (service.z - 8));
    expect(diagonal, closeTo(straight, 0.001));
    expect(straight, closeTo(WorldAvatarConfig.walkSpeed, 0.001));
  });

  test('corre mais rápido que anda', () {
    walk(frames: 60, directionX: 1, directionZ: 0, running: true);
    expect(service.x, closeTo(WorldAvatarConfig.runSpeed, 0.001));
  });

  test('o direcional cancela o destino tocado', () {
    service.setTarget(x: 5, z: 8);
    walk(frames: 1, directionX: 0, directionZ: 1, running: false);
    expect(service.hasTarget, isFalse);
    expect(service.isMoving, isTrue);
  });

  test('ignora entrada dentro da zona morta', () {
    walk(frames: 30, directionX: 0.05, directionZ: 0.05, running: false);
    expect(service.isMoving, isFalse);
    expect(service.z, 8);
  });

  test('vira o avatar para a direção do movimento', () {
    walk(frames: 60, directionX: 1, directionZ: 0, running: false);
    expect(service.heading, closeTo(math.pi / 2, 0.001));
  });

  test('não entra no lago nem sai da clareira', () {
    walk(frames: 600, directionX: 0, directionZ: -1, running: true);
    expect(
      math.sqrt(service.x * service.x + service.z * service.z),
      greaterThanOrEqualTo(WorldAvatarConfig.pondLimit - 0.001),
    );
    expect(service.isMoving, isFalse);
    walk(frames: 900, directionX: 0, directionZ: 1, running: true);
    expect(
      math.sqrt(service.x * service.x + service.z * service.z),
      lessThanOrEqualTo(WorldAvatarConfig.boundaryRadius + 0.001),
    );
  });

  test('leva destinos fora da área para a borda caminhável', () {
    final WorldPointModel pond = service.walkable(x: 0.5, z: 0);
    expect(pond.x, closeTo(WorldAvatarConfig.pondLimit, 0.001));
    final WorldPointModel center = service.walkable(x: 0, z: 0);
    expect(center.z, WorldAvatarConfig.pondLimit);
    final WorldPointModel outside = service.walkable(x: 0, z: 100);
    expect(outside.z, closeTo(WorldAvatarConfig.boundaryRadius, 0.001));
  });
}
