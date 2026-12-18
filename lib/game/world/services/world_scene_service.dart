import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/preload/models/preload_progress_model.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_animator_model.dart';
import '../../character/models/character_loaded_model.dart';
import '../../character/models/character_skin_model.dart';
import '../../character/services/character_animation_service.dart';
import '../../character/services/character_model_service.dart';
import '../configs/world_avatar_config.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_prop_model.dart';
import 'world_avatar_action_service.dart';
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
  static const List<LogicalKeyboardKey> _emoteKeys = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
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
  final WorldAvatarActionService actionService;
  final PreloadAssetService preloadService;
  final ValueNotifier<PreloadProgressModel> progress = ValueNotifier<PreloadProgressModel>(
    const PreloadProgressModel(value: 0, step: WorldTextsConfig.loadingStart),
  );
  int _warmupFrames = 0;
  late final three.Object3D _avatar;
  late final three.Mesh _marker;
  late final CharacterAnimatorModel _animator;
  int _playedVersion = -1;
  int _previousActionKeys = 0;
  bool _manualInput = false;
  bool _cameraHeld = false;
  bool _reducedMotion = false;
  double _stickX = 0;
  double _stickY = 0;
  final ValueNotifier<bool> running = ValueNotifier<bool>(false);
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
    required this.actionService,
    required this.preloadService,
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
      await preloadService.preload(
        paths: [
          for (final CharacterSkin skin in CharacterSkin.values) skin.assetPath,
        ],
        onProgress: _reportSkins,
      );
      await _report(value: 0.45, step: WorldTextsConfig.loadingWorld);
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
      await _report(value: 0.6, step: WorldTextsConfig.loadingAvatar);
      final CharacterLoadedModel loaded = await modelService.load(skin: WorldAvatarConfig.skin);
      _avatar = loaded.scene;
      scene.add(_avatar);
      await _report(value: 0.75, step: WorldTextsConfig.loadingAnimations);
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
      _reducedMotion = reducedMotion;
      actionService.configure(
        durations: {
          for (final CharacterAnimation animation in CharacterAnimation.values)
            animation: animationService.durationOf(animator: _animator, animation: animation),
        },
      );
      _playCurrent();
      cameraService.attachControls(
        orbit: WorldSceneConfig.orbit,
        camera: camera,
        listenableKey: threeJs.globalKey,
        reducedMotion: reducedMotion,
      );
      await _report(value: 0.85, step: WorldTextsConfig.loadingGraphics);
      threeJs.renderer?.compile(scene, camera);
      await _report(value: 0.95, step: WorldTextsConfig.loadingFrames);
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

  void setCameraHeld({
    required bool held,
  }) {
    _cameraHeld = held;
  }

  void toggleRunning() {
    if (!_ready) {
      return;
    }
    running.value = !running.value;
    logService.send('world_avatar_pace_changed running=${running.value}');
  }

  void requestAction({
    required CharacterAnimation action,
  }) {
    if (!_ready) {
      return;
    }
    if (action.isGesture) {
      motionService.cancelTarget();
    }
    final bool accepted = actionService.request(action: action, moving: _manualInput || motionService.isMoving);
    if (accepted && action == CharacterAnimation.jump) {
      motionService.jumpBoost();
    }
    logService.send('world_avatar_action action=${action.clipName} accepted=$accepted');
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
    _warmUp();
    final Set<LogicalKeyboardKey> keys = HardwareKeyboard.instance.logicalKeysPressed;
    final double throttle = (_stickY + _axis(keys: keys, positive: _forwardKeys, negative: _backKeys)).clamp(-1, 1);
    final double turn = (_stickX + _axis(keys: keys, positive: _rightKeys, negative: _leftKeys)).clamp(-1, 1);
    final bool running =
        this.running.value ||
        keys.contains(LogicalKeyboardKey.shiftLeft) ||
        keys.contains(LogicalKeyboardKey.shiftRight);
    _manualInput = throttle.abs() > WorldAvatarConfig.inputDeadZone || turn.abs() > WorldAvatarConfig.inputDeadZone;
    _readActionKeys(keys: keys);
    motionService.beginFrame();
    motionService.step(
      delta: delta,
      throttle: throttle,
      turn: turn,
      running: running && throttle >= 0,
      airborne: actionService.isJumping,
    );
    _marker.visible = motionService.hasTarget;
    actionService.update(
      delta: delta,
      moving: motionService.isMoving,
      steering: _manualInput || motionService.hasTarget,
      running: running && !motionService.isBackpedaling,
    );
    _placeAvatar();
    _playCurrent();
    _syncFeet();
    cameraService.follow(
      x: motionService.x,
      y: WorldSceneConfig.cameraTargetHeight,
      z: motionService.z,
    );
    cameraService.rotateYaw(angle: motionService.turned);
    _followBehind(delta: delta, throttle: throttle);
    cameraService.update(delta: delta);
    _animator.mixer.update(delta);
  }

  void _followBehind({
    required double delta,
    required double throttle,
  }) {
    if (_cameraHeld || throttle <= WorldAvatarConfig.inputDeadZone || !motionService.isMoving) {
      return;
    }
    final double behind = motionService.heading + math.pi;
    final double difference = math.atan2(
      math.sin(behind - cameraService.yaw),
      math.cos(behind - cameraService.yaw),
    );
    cameraService.rotateYaw(angle: difference * (1 - math.exp(-WorldAvatarConfig.cameraFollowRate * delta)));
  }

  void _reportSkins(int loaded, int total) {
    final double ratio = total == 0 ? 1 : loaded / total;
    progress.value = PreloadProgressModel(value: 0.05 + ratio * 0.35, step: WorldTextsConfig.loadingSkins);
  }

  Future<void> _report({
    required double value,
    required String step,
  }) async {
    progress.value = PreloadProgressModel(value: value, step: step);
    await Future<void>.delayed(Duration.zero);
  }

  void _warmUp() {
    if (progress.value.isComplete) {
      return;
    }
    _warmupFrames++;
    if (_warmupFrames < WorldAvatarConfig.warmupFrames) {
      return;
    }
    progress.value = const PreloadProgressModel(value: 1, step: WorldTextsConfig.loadingDone);
    logService.send('world_preload_complete cached_assets=${preloadService.cachedCount}');
  }

  void _placeAvatar() {
    _avatar.position.x = motionService.x;
    _avatar.position.z = motionService.z;
    _avatar.rotation.y = motionService.heading;
  }

  void _readActionKeys({
    required Set<LogicalKeyboardKey> keys,
  }) {
    int pressed = 0;
    if (keys.contains(LogicalKeyboardKey.space)) {
      pressed |= 1;
      if (_previousActionKeys & 1 == 0) {
        requestAction(action: CharacterAnimation.jump);
      }
    }
    final int emoteCount = CharacterAnimation.emotes.length < _emoteKeys.length
        ? CharacterAnimation.emotes.length
        : _emoteKeys.length;
    for (int index = 0; index < emoteCount; index++) {
      final int bit = 2 << index;
      if (keys.contains(_emoteKeys[index])) {
        pressed |= bit;
        if (_previousActionKeys & bit == 0) {
          requestAction(action: CharacterAnimation.emotes[index]);
        }
      }
    }
    _previousActionKeys = pressed;
  }

  void _playCurrent() {
    if (actionService.version == _playedVersion) {
      return;
    }
    _playedVersion = actionService.version;
    final CharacterAnimation animation = actionService.animation;
    final bool staticGesture = _reducedMotion && animation.isGesture;
    animationService.play(
      animator: _animator,
      animation: animation,
      fadeSeconds: WorldAvatarConfig.animationFadeSeconds,
      timeScale: animation == CharacterAnimation.walk || animation == CharacterAnimation.run
          ? _locomotionScale(animation: animation)
          : _timeScaleOf(animation: animation, speed: motionService.speed),
      startRatio: staticGesture ? WorldAvatarConfig.reducedMotionGestureRatio : actionService.startRatio,
    );
  }

  void _syncFeet() {
    final CharacterAnimation animation = actionService.animation;
    if (animation != CharacterAnimation.walk && animation != CharacterAnimation.run) {
      return;
    }
    animationService.setTimeScale(
      animator: _animator,
      timeScale: _locomotionScale(animation: animation),
    );
  }

  double _locomotionScale({
    required CharacterAnimation animation,
  }) {
    final double scale = math.max(
      _timeScaleOf(animation: animation, speed: motionService.speed),
      WorldAvatarConfig.minLocomotionTimeScale,
    );
    return motionService.isBackpedaling ? -scale : scale;
  }

  double _timeScaleOf({
    required CharacterAnimation animation,
    required double speed,
  }) {
    final double duration = animationService.durationOf(animator: _animator, animation: animation);
    switch (animation) {
      case CharacterAnimation.walk:
        return speed * duration / WorldAvatarConfig.skin.walkCycleMeters;
      case CharacterAnimation.run:
        return speed * duration / WorldAvatarConfig.skin.runCycleMeters;
      case CharacterAnimation.jump:
        return WorldAvatarConfig.jumpTimeScale;
      case CharacterAnimation.idle:
      case CharacterAnimation.wave:
      case CharacterAnimation.dance:
      case CharacterAnimation.yes:
      case CharacterAnimation.no:
        return _reducedMotion ? 0 : 1;
    }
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
    running.value = false;
    cameraService.dispose();
    propBuilderService.dispose();
    materialService.dispose();
  }
}
