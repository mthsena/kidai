import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_animator_model.dart';
import '../../character/models/character_loaded_model.dart';
import '../../character/services/character_animation_service.dart';
import '../../character/services/character_model_service.dart';
import '../configs/world_avatar_config.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../models/world_prop_model.dart';
import 'world_avatar_motion_service.dart';
import 'world_layout_service.dart';
import 'world_prop_builder_service.dart';

class WorldSceneService {
  static const List<LogicalKeyboardKey> _forwardKeys = [
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.keyW,
  ];
  static const List<LogicalKeyboardKey> _backKeys = [
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.keyS,
  ];
  static const List<LogicalKeyboardKey> _leftKeys = [
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.keyA,
  ];
  static const List<LogicalKeyboardKey> _rightKeys = [
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.keyD,
  ];
  final LogService logService;
  final WorldLayoutService layoutService;
  final RenderMaterialService materialService;
  final RenderLightingService lightingService;
  final WorldPropBuilderService propBuilderService;
  final RenderOrbitCameraService cameraService;
  final CharacterModelService modelService;
  final CharacterAnimationService animationService;
  final WorldAvatarMotionService motionService;
  late final three.Object3D _avatar;
  late final three.Mesh _marker;
  late final CharacterAnimatorModel _animator;
  CharacterAnimation _animation = CharacterAnimation.idle;
  double _stickX = 0;
  double _stickY = 0;
  bool _running = false;
  bool _ready = false;

  WorldSceneService({
    required this.logService,
    required this.layoutService,
    required this.materialService,
    required this.lightingService,
    required this.propBuilderService,
    required this.cameraService,
    required this.modelService,
    required this.animationService,
    required this.motionService,
  });

  bool get isReady {
    return _ready;
  }

  three.Settings settings() {
    return lightingService.settings();
  }

  Future<void> setup({
    required three.ThreeJS threeJs,
    required bool reducedMotion,
  }) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final three.Scene scene = three.Scene();
    final three.PerspectiveCamera camera = cameraService.buildCamera(
      orbit: WorldSceneConfig.orbit,
      aspect: threeJs.width / threeJs.height,
    );
    threeJs.scene = scene;
    threeJs.camera = camera;
    try {
      lightingService.addSky(
        scene: scene,
        fogColor: WorldPaletteConfig.fog,
        fogNear: WorldSceneConfig.fogNear,
        fogFar: WorldSceneConfig.fogFar,
      );
      lightingService.addLights(scene: scene, shadowExtent: WorldSceneConfig.shadowExtent);
      scene.add(propBuilderService.buildGround());
      final List<WorldPropModel> props = layoutService.buildProps();
      for (final WorldPropModel prop in props) {
        scene.add(propBuilderService.buildProp(prop: prop));
      }
      _marker = propBuilderService.buildTapMarker();
      scene.add(_marker);
      final CharacterLoadedModel loaded = await modelService.load(skin: WorldAvatarConfig.skin);
      _avatar = loaded.scene;
      scene.add(_avatar);
      _animator = animationService.prepare(loaded: loaded);
      if (!_animator.hasAnimations) {
        throw NotifierFailure('world_avatar_animations_missing skin=${WorldAvatarConfig.skin.skinId}');
      }
      motionService.reset(
        x: WorldSceneConfig.avatarX,
        z: WorldSceneConfig.avatarZ,
        heading: WorldSceneConfig.avatarRotationY,
      );
      _placeAvatar();
      animationService.play(
        animator: _animator,
        animation: _animation,
        fadeSeconds: WorldAvatarConfig.animationFadeSeconds,
      );
      cameraService.attachControls(
        orbit: WorldSceneConfig.orbit,
        camera: camera,
        listenableKey: threeJs.globalKey,
        reducedMotion: reducedMotion,
      );
      _ready = true;
      threeJs.addAnimationEvent(_update);
      logService.send(
        'world_scene_ready props=${props.length} meshes=${propBuilderService.meshCount + modelService.meshCount} '
        'materials=${materialService.materialCount} skin=${WorldAvatarConfig.skin.skinId} '
        'reduced_motion=$reducedMotion viewport=${threeJs.width.round()}x${threeJs.height.round()} '
        'setup_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('world_scene_setup_failed setup_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void setStick({
    required double x,
    required double y,
  }) {
    _stickX = x;
    _stickY = y;
  }

  void setRunning({
    required bool running,
  }) {
    _running = running;
  }

  void tapAt({
    required double screenX,
    required double screenY,
    required double width,
    required double height,
  }) {
    if (!_ready) {
      return;
    }
    final three.Vector3? point = cameraService.groundPoint(
      screenX: screenX,
      screenY: screenY,
      width: width,
      height: height,
    );
    if (point == null) {
      return;
    }
    motionService.setTarget(x: point.x, z: point.z);
    _marker.position.x = motionService.targetX;
    _marker.position.z = motionService.targetZ;
    _marker.visible = true;
    logService.send(
      'world_avatar_tap_target x=${motionService.targetX.toStringAsFixed(2)} '
      'z=${motionService.targetZ.toStringAsFixed(2)}',
    );
  }

  void _update(double delta) {
    final Set<LogicalKeyboardKey> keys = HardwareKeyboard.instance.logicalKeysPressed;
    final double forward = (_stickY + _axis(keys: keys, positive: _forwardKeys, negative: _backKeys)).clamp(-1, 1);
    final double right = (_stickX + _axis(keys: keys, positive: _rightKeys, negative: _leftKeys)).clamp(-1, 1);
    final double cameraX = cameraService.forwardX;
    final double cameraZ = cameraService.forwardZ;
    final double scale =
        1 / math.max(math.sqrt(cameraX * cameraX + cameraZ * cameraZ), WorldAvatarConfig.minCameraDistance);
    final double frontX = cameraX * scale;
    final double frontZ = cameraZ * scale;
    final bool running =
        _running || keys.contains(LogicalKeyboardKey.shiftLeft) || keys.contains(LogicalKeyboardKey.shiftRight);
    motionService.step(
      delta: delta,
      directionX: frontX * forward - frontZ * right,
      directionZ: frontZ * forward + frontX * right,
      running: running,
    );
    _marker.visible = motionService.hasTarget;
    _placeAvatar();
    _playFor(moving: motionService.isMoving, running: running);
    cameraService.follow(
      x: motionService.x,
      y: WorldSceneConfig.cameraTargetHeight,
      z: motionService.z,
    );
    cameraService.update();
    _animator.mixer.update(delta);
  }

  void _placeAvatar() {
    _avatar.position.x = motionService.x;
    _avatar.position.z = motionService.z;
    _avatar.rotation.y = motionService.heading;
  }

  void _playFor({
    required bool moving,
    required bool running,
  }) {
    final CharacterAnimation next = moving
        ? (running ? CharacterAnimation.run : CharacterAnimation.walk)
        : CharacterAnimation.idle;
    if (next == _animation) {
      return;
    }
    _animation = next;
    animationService.play(
      animator: _animator,
      animation: next,
      fadeSeconds: WorldAvatarConfig.animationFadeSeconds,
    );
  }

  double _axis({
    required Set<LogicalKeyboardKey> keys,
    required List<LogicalKeyboardKey> positive,
    required List<LogicalKeyboardKey> negative,
  }) {
    final double positiveValue = positive.any(keys.contains) ? 1 : 0;
    final double negativeValue = negative.any(keys.contains) ? 1 : 0;
    return positiveValue - negativeValue;
  }

  void dispose() {
    if (_ready) {
      animationService.stop(animator: _animator);
    }
    _ready = false;
    cameraService.dispose();
    propBuilderService.dispose();
    materialService.dispose();
  }
}
