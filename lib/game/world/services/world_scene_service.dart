import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_angle/flutter_angle.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/audio/models/audio_effect_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/env/configs/env_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/preload/configs/preload_config.dart';
import '../../../core/preload/models/preload_progress_model.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/settings/models/settings_quality_model.dart';
import '../../../core/settings/models/settings_shadow_model.dart';
import '../../../core/settings/services/settings_service.dart';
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
import '../models/world_minimap_model.dart';
import '../models/world_nameplate_model.dart';
import '../models/world_performance_model.dart';
import '../models/world_prop_model.dart';
import 'world_avatar_action_service.dart';
import 'world_avatar_motion_service.dart';
import 'world_contact_shadow_service.dart';
import 'world_crowd_service.dart';
import 'world_footstep_service.dart';
import 'world_input_service.dart';
import 'world_layout_service.dart';
import 'world_performance_service.dart';
import 'world_prop_builder_service.dart';
import 'world_quality_service.dart';
import 'world_static_batch_service.dart';

class WorldSceneService {
  final AudioService audioService;
  final WorldFootstepService footstepService;
  final LogService logService;
  final WorldLayoutService layoutService;
  final RenderMaterialService materialService;
  final RenderLightingService lightingService;
  final WorldPropBuilderService propBuilderService;
  final WorldStaticBatchService batchService;
  final RenderOrbitCameraService cameraService;
  final CharacterModelService modelService;
  final CharacterAnimationService animationService;
  final WorldAvatarMotionService motionService;
  final WorldAvatarActionService actionService;
  final PreloadAssetService preloadService;
  final WorldPerformanceService performanceService;
  final WorldCrowdService crowdService;
  final WorldInputService inputService;
  final SettingsService settingsService;
  final WorldContactShadowService contactShadowService;
  final WorldQualityService qualityService;
  final ValueNotifier<int> fps = ValueNotifier<int>(0);
  late three.Group _props;
  late three.Mesh _contactShadow;
  late three.FogBase _fog;
  SettingsQuality _appliedQuality = SettingsQuality.custom;
  double _renderClock = 0;
  double _fpsTime = 0;
  int _fpsFrames = 0;
  final ValueNotifier<WorldPerformanceModel> performance = ValueNotifier<WorldPerformanceModel>(
    WorldPerformanceModel.empty,
  );
  late final three.ThreeJS _threeJs;
  double _publishTimer = 0;
  double _logTimer = 0;
  final ValueNotifier<int> crowdCount = ValueNotifier<int>(0);
  late three.Scene _scene;
  final ValueNotifier<PreloadProgressModel> progress = ValueNotifier<PreloadProgressModel>(
    const PreloadProgressModel(value: 0, step: WorldTextsConfig.loadingWorld),
  );
  int _warmupFrames = 0;
  CharacterSkin _skin = CharacterSkin.boy01;
  late final three.Object3D _avatar;
  late final CharacterAnimatorModel _animator;
  int _playedVersion = -1;
  bool _manualInput = false;
  bool _cameraHeld = false;
  bool _reducedMotion = false;
  final ValueNotifier<WorldMinimapModel> minimap = ValueNotifier<WorldMinimapModel>(WorldMinimapModel.origin);
  List<WorldPropModel> minimapProps = const [];
  final ValueNotifier<WorldNameplateModel> nameplate = ValueNotifier<WorldNameplateModel>(
    WorldNameplateModel.hidden(),
  );
  final three.Vector3 _nameplatePoint = three.Vector3();
  late final three.PerspectiveCamera _camera;
  late three.Object3D _nameplateAnchor;
  late List<three.Object3D> _feet;
  final three.Vector3 _footPoint = three.Vector3();
  bool _wasAirborne = false;
  bool _avatarLoaded = false;
  bool _ready = false;

  WorldSceneService({
    required this.logService,
    required this.layoutService,
    required this.materialService,
    required this.lightingService,
    required this.propBuilderService,
    required this.batchService,
    required this.cameraService,
    required this.modelService,
    required this.animationService,
    required this.motionService,
    required this.actionService,
    required this.preloadService,
    required this.performanceService,
    required this.crowdService,
    required this.inputService,
    required this.audioService,
    required this.footstepService,
    required this.settingsService,
    required this.contactShadowService,
    required this.qualityService,
  });

  bool get isReady {
    return _ready;
  }

  three.Settings settings() {
    return lightingService.settings(quality: settingsService.settings.value);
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
    _scene = scene;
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
      _fog = scene.fog!;
      lightingService.addLights(
        scene: scene,
        shadowExtent: WorldSceneConfig.shadowExtent,
        quality: settingsService.settings.value,
      );
      scene.add(propBuilderService.buildGround());
      final List<WorldPropModel> props = layoutService.buildProps();
      minimapProps = props;
      final three.Group propRoot = three.Group();
      for (final WorldPropModel prop in props) {
        propRoot.add(propBuilderService.buildProp(prop: prop));
      }
      _props = batchService.merge(root: propRoot);
      scene.add(_props);
      _contactShadow = contactShadowService.build();
      scene.add(_contactShadow);
      await Future<void>.delayed(PreloadConfig.frameGap);
      await _report(value: 0.4, step: WorldTextsConfig.loadingAvatar);
      final CharacterLoadedModel loaded = await modelService.load(skin: _skin);
      _avatar = loaded.scene;
      _avatar.rotation.order = three.RotationOrders.yxz;
      scene.add(_avatar);
      _avatarLoaded = true;
      _nameplateAnchor = _findBone(name: WorldSceneConfig.nameplateBone);
      _feet = [
        for (final String bone in WorldSceneConfig.footBones) _findBone(name: bone),
      ];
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
        jump: _skin.jump,
      );
      _playCurrent();
      cameraService.attachControls(
        orbit: WorldSceneConfig.orbit,
        camera: camera,
        listenableKey: threeJs.globalKey,
        reducedMotion: reducedMotion,
      );
      _applySettings();
      settingsService.settings.addListener(_applySettings);
      threeJs.customRenderer = _render;
      await _report(value: 0.8, step: WorldTextsConfig.loadingGraphics);
      threeJs.renderer?.compile(scene, camera);
      await _report(value: 0.95, step: WorldTextsConfig.loadingFrames);
      _ready = true;
      threeJs.addAnimationEvent(_update);
      logService.send(
        'world_scene_ready props=${props.length} meshes=${propBuilderService.meshCount + modelService.meshCount} '
        'batches=${batchService.batchCount} batched_meshes=${batchService.sourceCount} '
        'materials=${materialService.materialCount} skin=${_skin.skinId} '
        'reduced_motion=$reducedMotion viewport=${threeJs.width.round()}x${threeJs.height.round()} '
        'setup_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('world_scene_setup_failed setup_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void setCameraHeld({
    required bool held,
  }) {
    _cameraHeld = held;
  }

  Future<void> setCrowd({
    required int target,
  }) async {
    if (!_ready || crowdService.resizing) {
      return;
    }
    final Stopwatch stopwatch = Stopwatch()..start();
    await crowdService.resize(
      scene: _scene,
      centerX: WorldSceneConfig.avatarX,
      centerZ: WorldSceneConfig.avatarZ,
      target: target,
    );
    performanceService.reset();
    crowdCount.value = crowdService.count;
    logService.send('world_benchmark characters=${crowdService.count} spawn_ms=${stopwatch.elapsedMilliseconds}');
  }

  bool get performanceVisible {
    return EnvConfig.appEnv == EnvMode.stag && settingsService.settings.value.showPerformance;
  }

  void _applySettings() {
    final SettingsModel settings = settingsService.settings.value;
    final three.Renderer renderer = _threeJs.renderer!;
    bool recompile = lightingService.applyShadow(renderer: renderer, shadow: settings.shadow);
    _contactShadow.visible = settings.shadow == SettingsShadow.off;
    lightingService.applyBrightness(brightness: settings.brightness);
    batchService.setVisible(
      batched: _props,
      material: materialService.invertedHullOutline(),
      visible: settings.outlines,
    );
    if ((_scene.fog != null) != settings.fog) {
      _scene.fog = settings.fog ? _fog : null;
      recompile = true;
    }
    if (recompile) {
      _refreshMaterials();
    }
    if (settings.quality != _appliedQuality) {
      _appliedQuality = settings.quality;
      qualityService.reset();
    }
    _publishPerformance();
  }

  void _refreshMaterials() {
    _scene.traverse((three.Object3D node) {
      if (node is three.Mesh) {
        (node.material as three.Material).needsUpdate = true;
      }
    });
  }

  Future<void> _render(three.Scene scene, three.Camera camera, FlutterAngleTexture texture, [double? dt]) async {
    _renderClock += dt ?? 0;
    final int limit = settingsService.settings.value.fpsLimit.fps;
    final double interval = limit > 0 ? 1 / limit : 0;
    if (_renderClock < interval * WorldSceneConfig.frameLimitTolerance) {
      return;
    }
    final double frameSeconds = _renderClock;
    _renderClock = limit > 0 ? math.min(math.max(_renderClock - interval, 0), interval) : 0;
    await _threeJs.render(scene, camera, texture, dt);
    _onFrameRendered(frameSeconds: frameSeconds, limit: limit);
  }

  void _onFrameRendered({
    required double frameSeconds,
    required int limit,
  }) {
    _measure(delta: frameSeconds);
    if (!progress.value.isComplete) {
      return;
    }
    _fpsTime += frameSeconds;
    _fpsFrames++;
    if (_fpsTime >= WorldSceneConfig.fpsPublishSeconds) {
      fps.value = (_fpsFrames / _fpsTime).round();
      _fpsTime = 0;
      _fpsFrames = 0;
    }
    if (settingsService.settings.value.quality != SettingsQuality.automatic) {
      return;
    }
    if (qualityService.shouldStepDown(frameSeconds: frameSeconds, limitFps: limit)) {
      settingsService.stepDownAutomatic();
    }
  }

  void requestAction({
    required CharacterAnimation action,
  }) {
    if (!_ready) {
      return;
    }
    final bool accepted = actionService.request(action: action, moving: _manualInput || motionService.isMoving);
    logService.send('world_avatar_action action=${action.clipName} accepted=$accepted');
  }

  void _update(double delta) {
    _warmUp();
    final double throttle = inputService.throttle;
    final double turn = inputService.turn;
    _manualInput = throttle.abs() > WorldAvatarConfig.inputDeadZone || turn.abs() > WorldAvatarConfig.inputDeadZone;
    final bool running = inputService.running.value;
    for (final CharacterAnimation action in inputService.drainActions()) {
      requestAction(action: action);
    }
    motionService.beginFrame();
    motionService.step(
      delta: delta,
      throttle: throttle,
      turn: turn,
      running: running,
      airborne: actionService.isAirborne,
    );
    actionService.update(
      delta: delta,
      moving: motionService.isMoving,
      steering: _manualInput,
      running: running && !motionService.isBackward,
    );
    if (actionService.consumeTakeoff()) {
      motionService.jumpBoost();
      audioService.effect(effect: AudioEffect.jump);
    }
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
    _playFeet();
    crowdService.update(delta);
    _publishNameplate();
    _publishMinimap();
  }

  three.Object3D _findBone({
    required String name,
  }) {
    final List<three.Object3D> bones = [];
    _avatar.traverse((three.Object3D node) {
      if (node.name == name) {
        bones.add(node);
      }
    });
    if (bones.isEmpty) {
      throw NotifierFailure('world_bone_missing bone=$name skin=${_skin.skinId}');
    }
    return bones.first;
  }

  void _playFeet() {
    final bool airborne = actionService.isAirborne;
    if (_wasAirborne && !airborne) {
      audioService.effect(effect: AudioEffect.land);
    }
    _wasAirborne = airborne;
    final CharacterAnimation animation = actionService.animation;
    final bool walking = animation == CharacterAnimation.walk || animation == CharacterAnimation.run;
    final int steps = footstepService.update(
      heights: [
        for (final three.Object3D foot in _feet) foot.getWorldPosition(_footPoint).y,
      ],
      active: walking && !airborne,
    );
    if (steps > 0) {
      audioService.effect(effect: AudioEffect.step);
    }
  }

  void _publishMinimap() {
    final WorldMinimapModel current = minimap.value;
    final double x = motionService.x;
    final double z = motionService.z;
    final double heading = motionService.heading;
    if ((current.x - x).abs() < WorldSceneConfig.minimapMinMove &&
        (current.z - z).abs() < WorldSceneConfig.minimapMinMove &&
        (current.heading - heading).abs() < WorldSceneConfig.minimapMinTurn) {
      return;
    }
    minimap.value = WorldMinimapModel(x: x, z: z, heading: heading);
  }

  void _publishNameplate() {
    _camera.updateMatrixWorld();
    _nameplateAnchor.getWorldPosition(_nameplatePoint);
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
        'world_performance ${_performanceSummary(snapshot: _snapshot())}',
      );
    }
  }

  void _publishPerformance() {
    if (!performanceVisible) {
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
      characters: crowdService.count,
      memoryMb: ProcessInfo.currentRss / (1024 * 1024),
    );
  }

  String _performanceSummary({
    required WorldPerformanceModel snapshot,
  }) {
    return 'fps=${snapshot.fps.toStringAsFixed(1)} avg_ms=${snapshot.averageMs.toStringAsFixed(2)} '
        'p95_ms=${snapshot.p95Ms.toStringAsFixed(2)} worst_ms=${snapshot.worstMs.toStringAsFixed(2)} '
        'calls=${snapshot.drawCalls} triangles=${snapshot.triangles} '
        'geometries=${snapshot.geometries} textures=${snapshot.textures} '
        'characters=${snapshot.characters} rss_mb=${snapshot.memoryMb.toStringAsFixed(0)}';
  }

  void _restoreCamera({
    required double delta,
  }) {
    if (_cameraHeld || !(_manualInput || motionService.isMoving)) {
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
    await Future<void>.delayed(PreloadConfig.frameGap);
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
    _avatar.position.y = actionService.jumpHeight;
    _avatar.rotation.y = motionService.heading;
    _avatar.rotation.x = _reducedMotion ? 0 : _jumpLean();
    contactShadowService.follow(
      shadow: _contactShadow,
      x: motionService.x,
      z: motionService.z,
      lift: actionService.jumpHeight,
    );
  }

  double _jumpLean() {
    final double pace = math.min(motionService.speed / WorldAvatarConfig.runSpeed, 1);
    return WorldAvatarConfig.jumpLean * pace * math.sin(math.pi * actionService.airProgress);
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
    if (animation == CharacterAnimation.jump) {
      animationService.setTimeScale(animator: _animator, timeScale: actionService.jumpTimeScale);
      return;
    }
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
    return motionService.isBackward ? -scale : scale;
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
        return actionService.jumpTimeScale;
      case CharacterAnimation.idle:
      case CharacterAnimation.wave:
      case CharacterAnimation.dance:
      case CharacterAnimation.yes:
      case CharacterAnimation.no:
        return _reducedMotion ? 0 : 1;
    }
  }

  void dispose() {
    settingsService.settings.removeListener(_applySettings);
    contactShadowService.dispose();
    lightingService.dispose();
    crowdService.dispose();
    if (_ready) {
      animationService.stop(animator: _animator);
    }
    if (_avatarLoaded) {
      _avatar.removeFromParent();
    }
    _ready = false;
    inputService.reset();
    cameraService.dispose();
    propBuilderService.dispose();
    batchService.dispose();
    materialService.dispose();
  }
}
