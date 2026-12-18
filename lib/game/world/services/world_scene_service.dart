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
import '../configs/world_performance_config.dart';
import '../configs/world_scene_config.dart';
import '../configs/world_texts_config.dart';
import '../configs/world_tour_config.dart';
import '../models/world_nameplate_model.dart';
import '../models/world_performance_model.dart';
import '../models/world_prop_model.dart';
import 'world_avatar_action_service.dart';
import 'world_avatar_motion_service.dart';
import 'world_avatar_tour_service.dart';
import 'world_layout_service.dart';
import 'world_performance_service.dart';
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
  final WorldAvatarTourService tourService;
  final WorldPerformanceService performanceService;
  final ValueNotifier<WorldPerformanceModel> performance = ValueNotifier<WorldPerformanceModel>(
    WorldPerformanceModel.empty,
  );
  final ValueNotifier<bool> touring = ValueNotifier<bool>(false);
  late final three.ThreeJS _threeJs;
  bool _performanceVisible = false;
  double _publishTimer = 0;
  double _logTimer = 0;
  final ValueNotifier<PreloadProgressModel> progress = ValueNotifier<PreloadProgressModel>(
    const PreloadProgressModel(value: 0, step: WorldTextsConfig.loadingWorld),
  );
  int _warmupFrames = 0;
  CharacterSkin _skin = CharacterSkin.boy01;
  late final three.Object3D _avatar;
  late final CharacterAnimatorModel _animator;
  int _playedVersion = -1;
  int _previousActionKeys = 0;
  bool _manualInput = false;
  bool _cameraHeld = false;
  bool _reducedMotion = false;
  double _stickX = 0;
  double _stickY = 0;
  final ValueNotifier<bool> running = ValueNotifier<bool>(true);
  final ValueNotifier<WorldNameplateModel> nameplate = ValueNotifier<WorldNameplateModel>(
    WorldNameplateModel.hidden(),
  );
  final three.Vector3 _nameplatePoint = three.Vector3();
  late final three.PerspectiveCamera _camera;
  late three.Object3D _nameplateAnchor;
  bool _avatarLoaded = false;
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
    required this.tourService,
    required this.performanceService,
  });

  bool get isReady {
    return _ready;
  }

  three.Settings settings() {
    return lightingService.settings();
  }

  Future<void> setup({
    required three.ThreeJS threeJs,
    required CharacterSkin skin,
    required bool reducedMotion,
  }) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    _skin = skin;
    final three.Scene scene = three.Scene();
    final three.PerspectiveCamera camera = cameraService.buildCamera(
      orbit: WorldSceneConfig.orbit,
      aspect: threeJs.width / threeJs.height,
    );
    threeJs.scene = scene;
    threeJs.camera = camera;
    _threeJs = threeJs;
    _camera = camera;
    try {
      await _report(value: 0.1, step: WorldTextsConfig.loadingWorld);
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
      await _report(value: 0.4, step: WorldTextsConfig.loadingAvatar);
      final CharacterLoadedModel loaded = await modelService.load(skin: _skin);
      _avatar = loaded.scene;
      scene.add(_avatar);
      _avatarLoaded = true;
      _nameplateAnchor = _findNameplateAnchor();
      await _report(value: 0.65, step: WorldTextsConfig.loadingAnimations);
      _animator = animationService.prepare(loaded: loaded);
      if (!_animator.hasAnimations) {
        throw NotifierFailure('world_avatar_animations_missing skin=${_skin.skinId}');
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
      await _report(value: 0.8, step: WorldTextsConfig.loadingGraphics);
      threeJs.renderer?.compile(scene, camera);
      await _report(value: 0.95, step: WorldTextsConfig.loadingFrames);
      _ready = true;
      threeJs.addAnimationEvent(_update);
      logService.send(
        'world_scene_ready props=${props.length} meshes=${propBuilderService.meshCount + modelService.meshCount} '
        'materials=${materialService.materialCount} skin=${_skin.skinId} '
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

  void togglePerformance() {
    _performanceVisible = !_performanceVisible;
    _publishPerformance();
    logService.send('world_performance_panel visible=$_performanceVisible');
  }

  bool get performanceVisible {
    return _performanceVisible;
  }

  void toggleTour() {
    if (!_ready) {
      return;
    }
    if (tourService.isActive) {
      _stopTour(reason: 'button');
      return;
    }
    motionService.reset(x: WorldTourConfig.startX, z: WorldTourConfig.startZ, heading: WorldTourConfig.startHeading);
    cameraService.follow(x: motionService.x, y: WorldSceneConfig.cameraTargetHeight, z: motionService.z);
    cameraService.rotateYaw(angle: _behindDifference());
    performanceService.reset();
    tourService.start();
    touring.value = true;
    logService.send('world_tour_started');
  }

  void _stopTour({
    required String reason,
  }) {
    tourService.stop();
    touring.value = false;
    logService.send('world_tour_stopped reason=$reason');
  }

  double _behindDifference() {
    final double behind = motionService.heading + math.pi;
    return math.atan2(math.sin(behind - cameraService.yaw), math.cos(behind - cameraService.yaw));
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
    final bool accepted = actionService.request(action: action, moving: _manualInput || motionService.isMoving);
    if (accepted && action == CharacterAnimation.jump) {
      motionService.jumpBoost();
    }
    logService.send('world_avatar_action action=${action.clipName} accepted=$accepted');
  }

  void _update(double delta) {
    _warmUp();
    _measure(delta: delta);
    final Set<LogicalKeyboardKey> keys = HardwareKeyboard.instance.logicalKeysPressed;
    final double manualThrottle = (_stickY + _axis(keys: keys, positive: _forwardKeys, negative: _backKeys)).clamp(
      -1,
      1,
    );
    final double manualTurn = (_stickX + _axis(keys: keys, positive: _rightKeys, negative: _leftKeys)).clamp(-1, 1);
    _manualInput =
        manualThrottle.abs() > WorldAvatarConfig.inputDeadZone || manualTurn.abs() > WorldAvatarConfig.inputDeadZone;
    if (tourService.isActive && _manualInput) {
      _stopTour(reason: 'player_input');
    }
    tourService.update(delta: delta, heading: motionService.heading);
    if (touring.value && !tourService.isActive) {
      touring.value = false;
      logService.send('world_tour_finished ${_performanceSummary(snapshot: _snapshot())}');
    }
    final bool touringNow = tourService.isActive;
    final double throttle = touringNow ? tourService.throttle : manualThrottle;
    final double turn = touringNow ? tourService.turn : manualTurn;
    final bool running = touringNow
        ? tourService.running
        : this.running.value ||
              keys.contains(LogicalKeyboardKey.shiftLeft) ||
              keys.contains(LogicalKeyboardKey.shiftRight);
    _readActionKeys(keys: keys);
    motionService.beginFrame();
    motionService.step(
      delta: delta,
      throttle: throttle,
      turn: turn,
      running: running,
      airborne: actionService.isJumping,
    );
    actionService.update(
      delta: delta,
      moving: motionService.isMoving,
      steering: _manualInput,
      running: running,
    );
    _placeAvatar();
    _playCurrent();
    _syncFeet();
    cameraService.follow(
      x: motionService.x,
      y: WorldSceneConfig.cameraTargetHeight,
      z: motionService.z,
    );
    if (!_cameraHeld) {
      cameraService.rotateYaw(angle: motionService.turned);
    }
    _restoreCamera(delta: delta);
    cameraService.update(delta: delta);
    _animator.mixer.update(delta);
    _publishNameplate();
  }

  three.Object3D _findNameplateAnchor() {
    final List<three.Object3D> anchors = [];
    _avatar.traverse((three.Object3D node) {
      if (node.name == WorldSceneConfig.nameplateBone) {
        anchors.add(node);
      }
    });
    if (anchors.isEmpty) {
      throw NotifierFailure('world_nameplate_bone_missing skin=${_skin.skinId}');
    }
    return anchors.first;
  }

  void _publishNameplate() {
    _camera.updateMatrixWorld();
    _nameplateAnchor.getWorldPosition(_nameplatePoint);
    _nameplatePoint.y += WorldSceneConfig.nameplateGap;
    _nameplatePoint.project(_camera);
    final bool visible = _nameplatePoint.z < 1 && _nameplatePoint.x.abs() <= 1 && _nameplatePoint.y.abs() <= 1;
    final double x = (_nameplatePoint.x + 1) / 2;
    final double y = (1 - _nameplatePoint.y) / 2;
    final WorldNameplateModel current = nameplate.value;
    if (current.visible == visible &&
        (current.x - x).abs() < WorldSceneConfig.nameplateMinMove &&
        (current.y - y).abs() < WorldSceneConfig.nameplateMinMove) {
      return;
    }
    nameplate.value = WorldNameplateModel(x: x, y: y, visible: visible);
  }

  void _measure({
    required double delta,
  }) {
    if (!progress.value.isComplete) {
      return;
    }
    performanceService.record(deltaSeconds: delta);
    _publishTimer += delta;
    _logTimer += delta;
    if (_publishTimer >= WorldPerformanceConfig.publishSeconds) {
      _publishTimer = 0;
      _publishPerformance();
    }
    if (_logTimer >= WorldPerformanceConfig.logSeconds) {
      _logTimer = 0;
      logService.send(
        'world_performance ${_performanceSummary(snapshot: _snapshot())} touring=${tourService.isActive}',
      );
    }
  }

  void _publishPerformance() {
    if (!_performanceVisible) {
      return;
    }
    performance.value = _snapshot();
  }

  WorldPerformanceModel _snapshot() {
    final three.Info? info = _threeJs.renderer?.info;
    return performanceService.snapshot(
      drawCalls: (info?.render['calls'] ?? 0).round(),
      triangles: (info?.render['triangles'] ?? 0).round(),
      geometries: info?.memory['geometries'] ?? 0,
      textures: info?.memory['textures'] ?? 0,
    );
  }

  String _performanceSummary({
    required WorldPerformanceModel snapshot,
  }) {
    return 'fps=${snapshot.fps.toStringAsFixed(1)} avg_ms=${snapshot.averageMs.toStringAsFixed(2)} '
        'p95_ms=${snapshot.p95Ms.toStringAsFixed(2)} worst_ms=${snapshot.worstMs.toStringAsFixed(2)} '
        'calls=${snapshot.drawCalls} triangles=${snapshot.triangles} '
        'geometries=${snapshot.geometries} textures=${snapshot.textures}';
  }

  void _restoreCamera({
    required double delta,
  }) {
    if (_cameraHeld) {
      return;
    }
    cameraService.restore(
      yaw: motionService.heading + math.pi,
      blend: _reducedMotion ? 1 : 1 - math.exp(-WorldAvatarConfig.cameraReturnRate * delta),
    );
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
    logService.send('world_scene_loaded cached_assets=${preloadService.cachedCount}');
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
    return scale;
  }

  double _timeScaleOf({
    required CharacterAnimation animation,
    required double speed,
  }) {
    final double duration = animationService.durationOf(animator: _animator, animation: animation);
    switch (animation) {
      case CharacterAnimation.walk:
        return speed * duration / _skin.walkCycleMeters;
      case CharacterAnimation.run:
        return speed * duration / _skin.runCycleMeters;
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
    if (_avatarLoaded) {
      _avatar.removeFromParent();
    }
    _ready = false;
    running.value = true;
    cameraService.dispose();
    propBuilderService.dispose();
    materialService.dispose();
  }
}
