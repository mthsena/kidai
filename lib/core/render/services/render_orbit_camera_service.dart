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
    _controls.minDistance = orbit.minDistance;
    _controls.maxDistance = orbit.maxDistance;
    _controls.minPolarAngle = orbit.minPolarAngle;
    _controls.maxPolarAngle = orbit.maxPolarAngle;
    _controls.rotateSpeed = orbit.rotateSpeed;
    _controls.zoomSpeed = orbit.zoomSpeed;
    _controls.enableDamping = !reducedMotion;
    _controls.dampingFactor = orbit.dampingFactor;
    _controls.update();
    _attached = true;
  }

  void update() {
    if (!_attached) {
      return;
    }
    _controls.update();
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

  double get forwardX {
    return _controls.target.x - _camera.position.x;
  }

  double get forwardZ {
    return _controls.target.z - _camera.position.z;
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
