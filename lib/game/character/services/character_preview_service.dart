import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../configs/character_preview_config.dart';
import '../models/character_animation_model.dart';
import '../models/character_animator_model.dart';
import '../models/character_loaded_model.dart';
import '../models/character_skin_model.dart';
import 'character_animation_service.dart';
import 'character_model_service.dart';

class CharacterPreviewService {
  final LogService logService;
  final RenderLightingService lightingService;
  final RenderMaterialService materialService;
  final RenderOrbitCameraService cameraService;
  final CharacterModelService modelService;
  final CharacterAnimationService animationService;
  final Map<CharacterSkin, three.Object3D> _models = {};
  final Map<CharacterSkin, CharacterAnimatorModel> _animators = {};
  CharacterSkin _visibleSkin = CharacterSkin.values.first;
  final List<three.BufferGeometry> _geometries = [];

  CharacterPreviewService({
    required this.logService,
    required this.lightingService,
    required this.materialService,
    required this.cameraService,
    required this.modelService,
    required this.animationService,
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
        _animators[skin] = animationService.prepare(loaded: loaded);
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
        cameraService.update(delta: delta);
        _animators[_visibleSkin]?.mixer.update(delta);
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
    return _animators[skin]?.hasAnimations ?? false;
  }

  void play({
    required CharacterAnimation animation,
  }) {
    final CharacterAnimatorModel? animator = _animators[_visibleSkin];
    if (animator == null) {
      return;
    }
    final bool played = animationService.play(
      animator: animator,
      animation: animation,
      fadeSeconds: CharacterPreviewConfig.animationFadeSeconds,
      timeScale: 1,
      startRatio: 0,
    );
    if (!played) {
      return;
    }
    logService.send('character_preview_animation skin=${_visibleSkin.skinId} animation=${animation.clipName}');
  }

  void dispose() {
    cameraService.dispose();
    for (final three.BufferGeometry geometry in _geometries) {
      geometry.dispose();
    }
    _geometries.clear();
    _models.clear();
    for (final CharacterAnimatorModel animator in _animators.values) {
      animationService.stop(animator: animator);
    }
    _animators.clear();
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
