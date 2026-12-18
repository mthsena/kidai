import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/configs/world_avatar_config.dart';
import 'package:skooland/game/world/configs/world_tour_config.dart';
import 'package:skooland/game/world/services/world_avatar_motion_service.dart';
import 'package:skooland/game/world/services/world_avatar_tour_service.dart';

void main() {
  test('percorre as oito direções andando e correndo, com curvas, sem sair da área', () {
    final WorldAvatarTourService tour = WorldAvatarTourService();
    final WorldAvatarMotionService motion = WorldAvatarMotionService();
    motion.reset(x: WorldTourConfig.startX, z: WorldTourConfig.startZ, heading: WorldTourConfig.startHeading);
    tour.start();
    final Set<int> visitedDirections = {};
    bool ranSomeTime = false;
    bool walkedSomeTime = false;
    int frames = 0;
    while (tour.isActive && frames < 60 * 60) {
      tour.update(delta: 1 / 60, heading: motion.heading);
      motion.beginFrame();
      motion.step(
        delta: 1 / 60,
        throttle: tour.throttle,
        turn: tour.turn,
        running: tour.running,
        airborne: false,
      );
      if (motion.isMoving) {
        final int direction = (motion.heading * 180 / math.pi + 360 + 22.5) % 360 ~/ 45;
        visitedDirections.add(direction);
        ranSomeTime = ranSomeTime || tour.running;
        walkedSomeTime = walkedSomeTime || !tour.running;
      }
      final double radius = math.sqrt(motion.x * motion.x + motion.z * motion.z);
      expect(radius, greaterThanOrEqualTo(WorldAvatarConfig.pondLimit - 0.001));
      expect(radius, lessThanOrEqualTo(WorldAvatarConfig.boundaryRadius + 0.001));
      frames++;
    }
    expect(tour.isActive, isFalse);
    expect(visitedDirections.length, 8);
    expect(ranSomeTime, isTrue);
    expect(walkedSomeTime, isTrue);
  });

  test('parar o passeio zera os comandos', () {
    final WorldAvatarTourService tour = WorldAvatarTourService();
    tour.start();
    tour.update(delta: 0.1, heading: 0);
    expect(tour.throttle, 1);
    tour.stop();
    expect(tour.isActive, isFalse);
    expect(tour.throttle, 0);
    expect(tour.turn, 0);
  });
}
