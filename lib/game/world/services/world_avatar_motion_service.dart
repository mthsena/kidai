import 'dart:math' as math;

import '../configs/world_avatar_config.dart';
import '../models/world_point_model.dart';

class WorldAvatarMotionService {
  double _x = 0;
  double _z = 0;
  double _heading = 0;
  double _velocityX = 0;
  double _velocityZ = 0;
  double _targetX = 0;
  double _targetZ = 0;
  double _turned = 0;
  double _flipTarget = 0;
  bool _hasTarget = false;
  bool _reversing = false;
  bool _flipping = false;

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

  double get turned {
    return _turned;
  }

  double get speed {
    return math.sqrt(_velocityX * _velocityX + _velocityZ * _velocityZ);
  }

  bool get isMoving {
    return speed > WorldAvatarConfig.movingSpeed;
  }

  bool get isTurningAround {
    return _flipping;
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
    _velocityX = 0;
    _velocityZ = 0;
    _turned = 0;
    _hasTarget = false;
    _reversing = false;
    _flipping = false;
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

  void cancelTarget() {
    _hasTarget = false;
  }

  void jumpBoost() {
    final double current = speed;
    if (current <= WorldAvatarConfig.movingSpeed) {
      return;
    }
    final double boosted = (current + WorldAvatarConfig.jumpBoost) / current;
    _velocityX *= boosted;
    _velocityZ *= boosted;
  }

  void beginFrame() {
    _turned = 0;
  }

  void step({
    required double delta,
    required double throttle,
    required double turn,
    required bool running,
    required bool airborne,
  }) {
    final double topSpeed = running ? WorldAvatarConfig.runSpeed : WorldAvatarConfig.walkSpeed;
    _turnAround(back: throttle < -WorldAvatarConfig.inputDeadZone, delta: delta);
    if (!_flipping && turn.abs() > WorldAvatarConfig.inputDeadZone) {
      _hasTarget = false;
      final double change = -turn * WorldAvatarConfig.keyboardTurnSpeed * delta;
      _heading = _wrap(_heading + change);
      _turned += change;
    }
    if (throttle.abs() > WorldAvatarConfig.inputDeadZone) {
      _hasTarget = false;
      final double desired = _flipping ? 0 : topSpeed;
      if (airborne) {
        _accelerate(
          desiredX: math.sin(_heading) * desired,
          desiredZ: math.cos(_heading) * desired,
          delta: delta,
          airborne: true,
        );
      } else {
        _accelerateAlongHeading(desired: desired, delta: delta);
      }
      _travel(delta: delta);
      return;
    }
    double desiredX = 0;
    double desiredZ = 0;
    if (_hasTarget) {
      final double toX = _targetX - _x;
      final double toZ = _targetZ - _z;
      final double remaining = math.sqrt(toX * toX + toZ * toZ);
      if (remaining <= WorldAvatarConfig.arriveDistance) {
        _hasTarget = false;
      } else {
        final double arriving = math.sqrt(2 * WorldAvatarConfig.groundDeceleration * remaining);
        final double targetSpeed = math.min(topSpeed, arriving);
        desiredX = toX / remaining * targetSpeed;
        desiredZ = toZ / remaining * targetSpeed;
      }
    }
    _accelerate(desiredX: desiredX, desiredZ: desiredZ, delta: delta, airborne: airborne);
    _travel(delta: delta);
    if (_hasTarget && isMoving && !airborne) {
      _heading = _turn(
        from: _heading,
        to: math.atan2(_velocityX, _velocityZ),
        maxStep: WorldAvatarConfig.turnSpeed * delta,
      );
    }
  }

  void _turnAround({
    required bool back,
    required double delta,
  }) {
    if (!back) {
      _reversing = false;
      _flipping = false;
      return;
    }
    if (!_reversing) {
      _reversing = true;
      _flipping = true;
      _hasTarget = false;
      _flipTarget = _wrap(_heading + math.pi);
    }
    if (!_flipping) {
      return;
    }
    _heading = _wrap(_turn(from: _heading, to: _flipTarget, maxStep: WorldAvatarConfig.quickTurnSpeed * delta));
    if (_wrap(_heading - _flipTarget).abs() <= WorldAvatarConfig.turnTolerance) {
      _heading = _flipTarget;
      _flipping = false;
    }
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

  void _accelerateAlongHeading({
    required double desired,
    required double delta,
  }) {
    final double forwardX = math.sin(_heading);
    final double forwardZ = math.cos(_heading);
    final double current = _velocityX * forwardX + _velocityZ * forwardZ;
    final bool slowing = desired.abs() < current.abs() || desired * current < 0;
    final double rate = slowing ? WorldAvatarConfig.groundDeceleration : WorldAvatarConfig.groundAcceleration;
    final double allowed = rate * delta;
    final double change = desired - current;
    final double next = change.abs() <= allowed ? desired : current + allowed * change.sign;
    _velocityX = forwardX * next;
    _velocityZ = forwardZ * next;
  }

  void _accelerate({
    required double desiredX,
    required double desiredZ,
    required double delta,
    required bool airborne,
  }) {
    final double changeX = desiredX - _velocityX;
    final double changeZ = desiredZ - _velocityZ;
    final double change = math.sqrt(changeX * changeX + changeZ * changeZ);
    if (change == 0) {
      return;
    }
    final bool slowing = desiredX * desiredX + desiredZ * desiredZ < _velocityX * _velocityX + _velocityZ * _velocityZ;
    final double rate = airborne
        ? WorldAvatarConfig.airAcceleration
        : (slowing ? WorldAvatarConfig.groundDeceleration : WorldAvatarConfig.groundAcceleration);
    final double allowed = rate * delta;
    if (change <= allowed) {
      _velocityX = desiredX;
      _velocityZ = desiredZ;
      return;
    }
    _velocityX += changeX / change * allowed;
    _velocityZ += changeZ / change * allowed;
  }

  void _travel({
    required double delta,
  }) {
    final double stepX = _velocityX * delta;
    final double stepZ = _velocityZ * delta;
    final double planned = math.sqrt(stepX * stepX + stepZ * stepZ);
    if (planned == 0) {
      return;
    }
    final WorldPointModel next = walkable(x: _x + stepX, z: _z + stepZ);
    final double movedX = next.x - _x;
    final double movedZ = next.z - _z;
    final double moved = math.sqrt(movedX * movedX + movedZ * movedZ);
    _x = next.x;
    _z = next.z;
    if (moved < planned * WorldAvatarConfig.stuckRatio) {
      _velocityX = 0;
      _velocityZ = 0;
      _hasTarget = false;
      return;
    }
    if (moved < planned) {
      _velocityX = movedX / delta;
      _velocityZ = movedZ / delta;
    }
  }

  double _turn({
    required double from,
    required double to,
    required double maxStep,
  }) {
    final double difference = _wrap(to - from);
    if (difference.abs() <= maxStep) {
      return to;
    }
    return from + maxStep * difference.sign;
  }

  double _wrap(double angle) {
    return math.atan2(math.sin(angle), math.cos(angle));
  }
}
