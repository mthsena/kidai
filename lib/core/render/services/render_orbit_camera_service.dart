import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../models/render_orbit_model.dart';

class RenderOrbitCameraService {
  late final three.OrbitControls _controls;
  late final three.Camera _camera;
  final three.Raycaster _raycaster = three.Raycaster();
  final three.Plane _ground = three.Plane(three.Vector3(0, 1, 0), 0);
  final three.Vector2 _pointer = three.Vector2();
  final three.Vector3 _hit = three.Vector3();
  bool _attached = false;
  bool _smoothZoom = false;
  double _zoomSmoothing = 0;
  double _minDistance = 0;
  double _maxDistance = 0;
  double _desiredDistance = 0;
  double _currentDistance = 0;
  double _defaultPolar = 0;

  three.PerspectiveCamera buildCamera({
    required RenderOrbitModel orbit,
    required double aspect,
  }) {
    final three.PerspectiveCamera camera = three.PerspectiveCamera(
      orbit.fieldOfView,
      aspect,
      orbit.near,
      orbit.far,
    );
    final three.Vector3 target = _target(orbit: orbit);
    camera.position.setValues(target.x, target.y + orbit.offsetY, target.z + orbit.offsetZ);
    camera.lookAt(target);
    return camera;
  }

  void attachControls({
    required RenderOrbitModel orbit,
    required three.Camera camera,
    required GlobalKey<three.PeripheralsState> listenableKey,
    required bool reducedMotion,
  }) {
    _camera = camera;
    _controls = three.OrbitControls(camera, listenableKey);
    _controls.target.setFrom(_target(orbit: orbit));
    _controls.enablePan = false;
    _controls.mouseButtons['right'] = three.Mouse.rotate;
    _controls.minDistance = orbit.minDistance;
    _controls.maxDistance = orbit.maxDistance;
    _controls.minPolarAngle = orbit.minPolarAngle;
    _controls.maxPolarAngle = orbit.maxPolarAngle;
    _controls.rotateSpeed = orbit.rotateSpeed;
    _controls.zoomSpeed = orbit.zoomSpeed;
    _controls.enableDamping = orbit.damping && !reducedMotion;
    _controls.dampingFactor = orbit.dampingFactor;
    _controls.update();
    _defaultPolar = math.atan2(orbit.offsetZ, orbit.offsetY);
    _smoothZoom = !reducedMotion;
    _zoomSmoothing = orbit.zoomSmoothing;
    _minDistance = orbit.minDistance;
    _maxDistance = orbit.maxDistance;
    _currentDistance = _distance();
    _desiredDistance = _currentDistance;
    _attached = true;
  }

  void update({
    required double delta,
  }) {
    if (!_attached) {
      return;
    }
    _controls.update();
    if (!_smoothZoom || _currentDistance <= 0) {
      return;
    }
    final double measured = _distance();
    _desiredDistance = (_desiredDistance * measured / _currentDistance).clamp(_minDistance, _maxDistance);
    final double blend = 1 - math.exp(-_zoomSmoothing * delta);
    _currentDistance += (_desiredDistance - _currentDistance) * blend;
    final double ratio = _currentDistance / measured;
    final three.Vector3 target = _controls.target;
    _camera.position.setValues(
      target.x + (_camera.position.x - target.x) * ratio,
      target.y + (_camera.position.y - target.y) * ratio,
      target.z + (_camera.position.z - target.z) * ratio,
    );
  }

  double _distance() {
    return _camera.position.distanceTo(_controls.target);
  }

  void follow({
    required double x,
    required double y,
    required double z,
  }) {
    if (!_attached) {
      return;
    }
    final double deltaX = x - _controls.target.x;
    final double deltaY = y - _controls.target.y;
    final double deltaZ = z - _controls.target.z;
    _controls.target.setValues(x, y, z);
    _camera.position.setValues(
      _camera.position.x + deltaX,
      _camera.position.y + deltaY,
      _camera.position.z + deltaZ,
    );
  }

  double get yaw {
    return math.atan2(_camera.position.x - _controls.target.x, _camera.position.z - _controls.target.z);
  }

  void restore({
    required double yaw,
    required double blend,
  }) {
    if (!_attached) {
      return;
    }
    final three.Vector3 target = _controls.target;
    final double offsetX = _camera.position.x - target.x;
    final double offsetY = _camera.position.y - target.y;
    final double offsetZ = _camera.position.z - target.z;
    final double radius = math.sqrt(offsetX * offsetX + offsetY * offsetY + offsetZ * offsetZ);
    if (radius == 0) {
      return;
    }
    final double currentYaw = math.atan2(offsetX, offsetZ);
    final double currentPolar = math.acos((offsetY / radius).clamp(-1, 1));
    final double yawChange = math.atan2(math.sin(yaw - currentYaw), math.cos(yaw - currentYaw));
    final double nextYaw = currentYaw + yawChange * blend;
    final double nextPolar = currentPolar + (_defaultPolar - currentPolar) * blend;
    _camera.position.setValues(
      target.x + radius * math.sin(nextPolar) * math.sin(nextYaw),
      target.y + radius * math.cos(nextPolar),
      target.z + radius * math.sin(nextPolar) * math.cos(nextYaw),
    );
  }

  void rotateYaw({
    required double angle,
  }) {
    if (!_attached || angle == 0) {
      return;
    }
    final three.Vector3 target = _controls.target;
    final double offsetX = _camera.position.x - target.x;
    final double offsetZ = _camera.position.z - target.z;
    final double cosine = math.cos(angle);
    final double sine = math.sin(angle);
    _camera.position.x = target.x + offsetX * cosine + offsetZ * sine;
    _camera.position.z = target.z - offsetX * sine + offsetZ * cosine;
  }

  three.Vector3? groundPoint({
    required double screenX,
    required double screenY,
    required double width,
    required double height,
  }) {
    if (!_attached || width <= 0 || height <= 0) {
      return null;
    }
    _pointer.setValues(screenX / width * 2 - 1, -(screenY / height) * 2 + 1);
    _raycaster.setFromCamera(_pointer, _camera);
    return _raycaster.ray.intersectPlane(_ground, _hit);
  }

  void dispose() {
    if (!_attached) {
      return;
    }
    _controls.dispose();
    _attached = false;
  }

  three.Vector3 _target({
    required RenderOrbitModel orbit,
  }) {
    return three.Vector3(orbit.targetX, orbit.targetY, orbit.targetZ);
  }
}
