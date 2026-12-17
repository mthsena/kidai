import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../models/render_orbit_model.dart';

class RenderOrbitCameraService {
  late final three.OrbitControls _controls;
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
