import 'package:flutter/widgets.dart';
import 'package:three_js/three_js.dart' as three;

import '../configs/world_scene_config.dart';

class WorldCameraService {
  late final three.OrbitControls _controls;
  bool _attached = false;

  three.PerspectiveCamera buildCamera({
    required double aspect,
  }) {
    final three.PerspectiveCamera camera = three.PerspectiveCamera(
      WorldSceneConfig.cameraFieldOfView,
      aspect,
      WorldSceneConfig.cameraNear,
      WorldSceneConfig.cameraFar,
    );
    final three.Vector3 target = _target();
    camera.position.setValues(
      target.x,
      target.y + WorldSceneConfig.cameraOffsetY,
      target.z + WorldSceneConfig.cameraOffsetZ,
    );
    camera.lookAt(target);
    return camera;
  }

  void attachControls({
    required three.Camera camera,
    required GlobalKey<three.PeripheralsState> listenableKey,
    required bool reducedMotion,
  }) {
    _controls = three.OrbitControls(camera, listenableKey);
    _controls.target.setFrom(_target());
    _controls.enablePan = false;
    _controls.minDistance = WorldSceneConfig.cameraMinDistance;
    _controls.maxDistance = WorldSceneConfig.cameraMaxDistance;
    _controls.minPolarAngle = WorldSceneConfig.cameraMinPolarAngle;
    _controls.maxPolarAngle = WorldSceneConfig.cameraMaxPolarAngle;
    _controls.rotateSpeed = WorldSceneConfig.cameraRotateSpeed;
    _controls.zoomSpeed = WorldSceneConfig.cameraZoomSpeed;
    _controls.enableDamping = !reducedMotion;
    _controls.dampingFactor = WorldSceneConfig.cameraDampingFactor;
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

  three.Vector3 _target() {
    return three.Vector3(
      WorldSceneConfig.avatarX,
      WorldSceneConfig.cameraTargetHeight,
      WorldSceneConfig.avatarZ,
    );
  }
}
