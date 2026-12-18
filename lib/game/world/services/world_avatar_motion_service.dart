import 'dart:math' as math;

import '../configs/world_avatar_config.dart';
import '../models/world_point_model.dart';

class WorldAvatarMotionService {
  double _x = 0;
  double _z = 0;
  double _heading = 0;
  double _targetX = 0;
  double _targetZ = 0;
  bool _hasTarget = false;
  bool _isMoving = false;

  double get x {
    return _x;
  }

  double get z {
    return _z;
  }

  double get heading {
    return _heading;
  }

  double get targetX {
    return _targetX;
  }

  double get targetZ {
    return _targetZ;
  }

  bool get hasTarget {
    return _hasTarget;
  }

  bool get isMoving {
    return _isMoving;
  }

  void reset({
    required double x,
    required double z,
    required double heading,
  }) {
    final WorldPointModel start = walkable(x: x, z: z);
    _x = start.x;
    _z = start.z;
    _heading = heading;
    _hasTarget = false;
    _isMoving = false;
  }

  void setTarget({
    required double x,
    required double z,
  }) {
    final WorldPointModel target = walkable(x: x, z: z);
    _targetX = target.x;
    _targetZ = target.z;
    _hasTarget = true;
  }

  void step({
    required double delta,
    required double directionX,
    required double directionZ,
    required bool running,
  }) {
    final double distance = (running ? WorldAvatarConfig.runSpeed : WorldAvatarConfig.walkSpeed) * delta;
    final double inputLength = math.sqrt(directionX * directionX + directionZ * directionZ);
    if (inputLength > WorldAvatarConfig.inputDeadZone) {
      _hasTarget = false;
      _advance(
        moveX: directionX / inputLength,
        moveZ: directionZ / inputLength,
        distance: distance,
        turnStep: WorldAvatarConfig.turnSpeed * delta,
      );
      return;
    }
    if (!_hasTarget) {
      _isMoving = false;
      return;
    }
    final double toX = _targetX - _x;
    final double toZ = _targetZ - _z;
    final double remaining = math.sqrt(toX * toX + toZ * toZ);
    if (remaining <= WorldAvatarConfig.arriveDistance) {
      _hasTarget = false;
      _isMoving = false;
      return;
    }
    _advance(
      moveX: toX / remaining,
      moveZ: toZ / remaining,
      distance: math.min(distance, remaining),
      turnStep: WorldAvatarConfig.turnSpeed * delta,
    );
  }

  WorldPointModel walkable({
    required double x,
    required double z,
  }) {
    final double distance = math.sqrt(x * x + z * z);
    if (distance > WorldAvatarConfig.boundaryRadius) {
      final double scale = WorldAvatarConfig.boundaryRadius / distance;
      return WorldPointModel(x: x * scale, z: z * scale);
    }
    if (distance >= WorldAvatarConfig.pondLimit) {
      return WorldPointModel(x: x, z: z);
    }
    if (distance == 0) {
      return const WorldPointModel(x: 0, z: WorldAvatarConfig.pondLimit);
    }
    final double scale = WorldAvatarConfig.pondLimit / distance;
    return WorldPointModel(x: x * scale, z: z * scale);
  }

  void _advance({
    required double moveX,
    required double moveZ,
    required double distance,
    required double turnStep,
  }) {
    final WorldPointModel next = walkable(x: _x + moveX * distance, z: _z + moveZ * distance);
    final double movedX = next.x - _x;
    final double movedZ = next.z - _z;
    final double moved = math.sqrt(movedX * movedX + movedZ * movedZ);
    _heading = _turn(from: _heading, to: math.atan2(moveX, moveZ), maxStep: turnStep);
    if (moved < distance * WorldAvatarConfig.stuckRatio) {
      _hasTarget = false;
      _isMoving = false;
      return;
    }
    _x = next.x;
    _z = next.z;
    _isMoving = true;
  }

  double _turn({
    required double from,
    required double to,
    required double maxStep,
  }) {
    final double difference = math.atan2(math.sin(to - from), math.cos(to - from));
    if (difference.abs() <= maxStep) {
      return to;
    }
    return from + maxStep * difference.sign;
  }
}
