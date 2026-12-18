import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/game/world/configs/world_avatar_config.dart';
import 'package:kidai/game/world/models/world_point_model.dart';
import 'package:kidai/game/world/services/world_avatar_motion_service.dart';

void main() {
  late WorldAvatarMotionService service;

  setUp(() {
    service = WorldAvatarMotionService();
    service.reset(x: 0, z: 8, heading: 0);
  });

  void drive({
    required int frames,
    double throttle = 0,
    double turn = 0,
    bool running = false,
    bool airborne = false,
  }) {
    for (int frame = 0; frame < frames; frame++) {
      service.beginFrame();
      service.step(delta: 1 / 60, throttle: throttle, turn: turn, running: running, airborne: airborne);
    }
  }

  test('para frente anda para onde o personagem olha', () {
    service.reset(x: 8, z: 8, heading: math.pi / 2);
    drive(frames: 60, throttle: 1);
    expect(service.x, greaterThan(8.5));
    expect(service.z, closeTo(8, 0.001));
    expect(service.heading, closeTo(math.pi / 2, 0.001));
  });

  test('para trás dá meia-volta rápida e anda na nova direção', () {
    drive(frames: 6, throttle: -1);
    expect(service.isTurningAround, isTrue);
    expect(service.turned, 0);
    drive(frames: 6, throttle: -1);
    expect(service.isTurningAround, isFalse);
    expect(service.heading.abs(), closeTo(math.pi, 0.001));
    drive(frames: 60, throttle: -1);
    expect(service.z, lessThan(8));
    expect(service.speed, closeTo(WorldAvatarConfig.walkSpeed, 0.001));
  });

  test('segurar para trás não fica girando sem parar', () {
    drive(frames: 120, throttle: -1);
    expect(service.heading.abs(), closeTo(math.pi, 0.001));
  });

  test('soltar e apertar para trás de novo dá outra meia-volta', () {
    drive(frames: 30, throttle: -1);
    drive(frames: 1);
    drive(frames: 30, throttle: -1);
    expect(service.heading, closeTo(0, 0.001));
  });

  test('os lados giram o personagem e informam o giro para a câmera', () {
    service.beginFrame();
    service.step(delta: 0.5, throttle: 0, turn: 1, running: false, airborne: false);
    expect(service.heading, closeTo(-WorldAvatarConfig.keyboardTurnSpeed * 0.5, 0.001));
    expect(service.turned, closeTo(-WorldAvatarConfig.keyboardTurnSpeed * 0.5, 0.001));
    expect(service.isMoving, isFalse);
  });

  test('girar correndo muda a direção na hora, sem derrapar', () {
    service.reset(x: 10, z: 0, heading: 0);
    drive(frames: 120, throttle: 1, running: true);
    drive(frames: 20, throttle: 1, turn: 1, running: true);
    final double velocityHeading = service.heading;
    expect(service.speed, closeTo(WorldAvatarConfig.runSpeed, 0.001));
    expect(velocityHeading, lessThan(0));
  });

  test('acelera até a velocidade de andar sem saltos', () {
    drive(frames: 1, throttle: 1);
    expect(service.speed, lessThan(WorldAvatarConfig.walkSpeed));
    drive(frames: 60, throttle: 1);
    expect(service.speed, closeTo(WorldAvatarConfig.walkSpeed, 0.001));
  });

  test('não para do nada ao soltar o comando', () {
    drive(frames: 120, throttle: 1, running: true);
    drive(frames: 1, running: true);
    expect(service.isMoving, isTrue);
    drive(frames: 120, running: true);
    expect(service.isMoving, isFalse);
  });

  test('no ar mantém o embalo e o impulso do pulo', () {
    drive(frames: 120, throttle: 1, running: true);
    service.jumpBoost();
    expect(service.speed, closeTo(WorldAvatarConfig.runSpeed + WorldAvatarConfig.jumpBoost, 0.001));
    drive(frames: 30, running: true, airborne: true);
    expect(service.speed, greaterThan(WorldAvatarConfig.runSpeed));
  });

  test('parado, o pulo não dá impulso', () {
    service.jumpBoost();
    expect(service.speed, 0);
  });

  test('chega ao destino tocado virando no caminho, desacelera e para', () {
    service.setTarget(x: 3, z: 9);
    drive(frames: 360);
    expect(service.x, closeTo(3, WorldAvatarConfig.arriveDistance));
    expect(service.z, closeTo(9, WorldAvatarConfig.arriveDistance));
    expect(service.hasTarget, isFalse);
    expect(service.heading, greaterThan(0));
  });

  test('qualquer comando cancela o destino tocado', () {
    service.setTarget(x: 5, z: 8);
    drive(frames: 1, turn: 1);
    expect(service.hasTarget, isFalse);
  });

  test('ignora entrada dentro da zona morta', () {
    drive(frames: 30, throttle: 0.05, turn: 0.05);
    expect(service.isMoving, isFalse);
    expect(service.heading, 0);
  });

  test('não entra no lago nem sai da clareira', () {
    service.reset(x: 0, z: 8, heading: math.pi);
    drive(frames: 600, throttle: 1, running: true);
    expect(
      math.sqrt(service.x * service.x + service.z * service.z),
      greaterThanOrEqualTo(WorldAvatarConfig.pondLimit - 0.001),
    );
    service.reset(x: 0, z: 8, heading: 0);
    drive(frames: 900, throttle: 1, running: true);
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
