import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../configs/character_preview_config.dart';
import '../models/character_animation_model.dart';
import '../models/character_loaded_model.dart';
import '../models/character_skin_model.dart';
import 'character_model_service.dart';

class CharacterPreviewService {
  final LogService logService;
  final RenderLightingService lightingService;
  final RenderMaterialService materialService;
  final RenderOrbitCameraService cameraService;
  final CharacterModelService modelService;
  final Map<CharacterSkin, three.Object3D> _models = {};
  final Map<CharacterSkin, three.AnimationMixer> _mixers = {};
  final Map<CharacterSkin, Map<String, three.AnimationAction>> _actions = {};
  final Map<CharacterSkin, three.AnimationAction> _playing = {};
  CharacterSkin _visibleSkin = CharacterSkin.values.first;
  final List<three.BufferGeometry> _geometries = [];

  CharacterPreviewService({
    required this.logService,
    required this.lightingService,
    required this.materialService,
    required this.cameraService,
    required this.modelService,
  });

  three.Settings settings() {
    return lightingService.settings();
  }

  Future<void> setup({
    required three.ThreeJS threeJs,
    required CharacterSkin initialSkin,
    required bool reducedMotion,
  }) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final three.Scene scene = three.Scene();
    final three.PerspectiveCamera camera = cameraService.buildCamera(
      orbit: CharacterPreviewConfig.orbit,
      aspect: threeJs.width / threeJs.height,
    );
    threeJs.scene = scene;
    threeJs.camera = camera;
    try {
      lightingService.addSky(
        scene: scene,
        fogColor: CharacterPreviewConfig.fogColor,
        fogNear: CharacterPreviewConfig.fogNear,
        fogFar: CharacterPreviewConfig.fogFar,
      );
      lightingService.addLights(scene: scene, shadowExtent: CharacterPreviewConfig.shadowExtent);
      scene.add(_buildGround());
      for (final CharacterSkin skin in CharacterSkin.values) {
        final CharacterLoadedModel loaded = await modelService.load(skin: skin);
        final three.Object3D model = loaded.scene;
        model.rotation.y = CharacterPreviewConfig.modelRotationY;
        model.visible = skin == initialSkin;
        _models[skin] = model;
        _prepareAnimations(skin: skin, loaded: loaded);
        scene.add(model);
      }
      cameraService.attachControls(
        orbit: CharacterPreviewConfig.orbit,
        camera: camera,
        listenableKey: threeJs.globalKey,
        reducedMotion: reducedMotion,
      );
      _visibleSkin = initialSkin;
      play(animation: CharacterAnimation.idle);
      threeJs.addAnimationEvent((double delta) {
        cameraService.update();
        _mixers[_visibleSkin]?.update(delta);
      });
      logService.send(
        'character_preview_ready models=${_models.length} meshes=${modelService.meshCount} '
        'skin=${initialSkin.skinId} reduced_motion=$reducedMotion setup_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('character_preview_setup_failed setup_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void show({
    required CharacterSkin skin,
  }) {
    for (final MapEntry<CharacterSkin, three.Object3D> entry in _models.entries) {
      entry.value.visible = entry.key == skin;
    }
    _visibleSkin = skin;
    logService.send('character_preview_skin_changed skin=${skin.skinId}');
  }

  bool hasAnimations({
    required CharacterSkin skin,
  }) {
    return _actions.containsKey(skin);
  }

  void play({
    required CharacterAnimation animation,
  }) {
    final three.AnimationAction? next = _actions[_visibleSkin]?[animation.clipName];
    if (next == null) {
      return;
    }
    final three.AnimationAction? current = _playing[_visibleSkin];
    next.reset();
    next.setLoop(animation.loops ? three.LoopRepeat : three.LoopOnce, animation.loops ? double.maxFinite.toInt() : 1);
    next.clampWhenFinished = !animation.loops;
    next.play();
    if (current != null && current != next) {
      current.crossFadeTo(next, CharacterPreviewConfig.animationFadeSeconds, false);
    }
    _playing[_visibleSkin] = next;
    logService.send('character_preview_animation skin=${_visibleSkin.skinId} animation=${animation.clipName}');
  }

  void _prepareAnimations({
    required CharacterSkin skin,
    required CharacterLoadedModel loaded,
  }) {
    if (loaded.clips.isEmpty) {
      return;
    }
    final three.AnimationMixer mixer = three.AnimationMixer(loaded.scene);
    final Map<String, three.AnimationAction> actions = {};
    for (final three.AnimationClip clip in loaded.clips) {
      final three.AnimationAction? action = mixer.clipAction(clip);
      if (action != null) {
        actions[clip.name] = action;
      }
    }
    _mixers[skin] = mixer;
    _actions[skin] = actions;
  }

  void dispose() {
    cameraService.dispose();
    for (final three.BufferGeometry geometry in _geometries) {
      geometry.dispose();
    }
    _geometries.clear();
    _models.clear();
    for (final three.AnimationMixer mixer in _mixers.values) {
      mixer.stopAllAction();
    }
    _mixers.clear();
    _actions.clear();
    _playing.clear();
    materialService.dispose();
  }

  three.Mesh _buildGround() {
    final three.BufferGeometry geometry = three.CylinderGeometry(
      CharacterPreviewConfig.groundRadius,
      CharacterPreviewConfig.groundRadius,
      CharacterPreviewConfig.groundHeight,
      CharacterPreviewConfig.groundSegments,
    );
    _geometries.add(geometry);
    final three.Mesh ground = three.Mesh(
      geometry,
      materialService.toon(color: CharacterPreviewConfig.groundColor),
    );
    ground.position.y = -CharacterPreviewConfig.groundHeight / 2;
    ground.receiveShadow = true;
    return ground;
  }
}
