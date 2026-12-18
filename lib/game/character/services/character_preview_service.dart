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
  final List<three.BufferGeometry> _geometries = [];
  CharacterSkin _visibleSkin = CharacterSkin.values.first;
  bool _hasVisible = false;
  double _horizontalShift = 0;
  double _viewWidth = 0;
  double _viewHeight = 0;
  double _appliedShift = 0;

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
    required List<CharacterSkin> skins,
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
      scene.background = three.Color.fromHex32(CharacterPreviewConfig.backgroundColor);
      lightingService.addLights(scene: scene, shadowExtent: CharacterPreviewConfig.shadowExtent);
      scene.add(
        _pedestalPart(
          radius: CharacterPreviewConfig.pedestalBaseRadius,
          height: CharacterPreviewConfig.pedestalBaseHeight,
          color: CharacterPreviewConfig.pedestalBaseColor,
          top: -CharacterPreviewConfig.pedestalTopHeight,
        ),
      );
      scene.add(
        _pedestalPart(
          radius: CharacterPreviewConfig.pedestalTopRadius,
          height: CharacterPreviewConfig.pedestalTopHeight,
          color: CharacterPreviewConfig.pedestalTopColor,
          top: 0,
        ),
      );
      for (final CharacterSkin skin in skins) {
        final CharacterLoadedModel loaded = await modelService.load(skin: skin);
        final three.Object3D model = loaded.scene;
        model.rotation.y = CharacterPreviewConfig.modelRotationY;
        model.visible = false;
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
      threeJs.addAnimationEvent((double delta) {
        _applyShift(threeJs: threeJs, camera: camera);
        cameraService.update(delta: delta);
        if (_hasVisible) {
          _animators[_visibleSkin]?.mixer.update(delta);
        }
      });
      logService.send(
        'character_preview_ready models=${_models.length} meshes=${modelService.meshCount} '
        'reduced_motion=$reducedMotion setup_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('character_preview_setup_failed setup_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void setHorizontalShift({
    required double pixels,
  }) {
    _horizontalShift = pixels;
  }

  void show({
    required CharacterSkin skin,
  }) {
    for (final MapEntry<CharacterSkin, three.Object3D> entry in _models.entries) {
      entry.value.visible = entry.key == skin;
    }
    final bool changed = !_hasVisible || _visibleSkin != skin;
    _visibleSkin = skin;
    _hasVisible = _models.containsKey(skin);
    if (changed) {
      logService.send('character_preview_skin_changed skin=${skin.skinId}');
    }
  }

  void play({
    required CharacterAnimation animation,
  }) {
    final CharacterAnimatorModel? animator = _animators[_visibleSkin];
    if (!_hasVisible || animator == null) {
      return;
    }
    animationService.play(
      animator: animator,
      animation: animation,
      fadeSeconds: CharacterPreviewConfig.animationFadeSeconds,
      timeScale: 1,
      startRatio: 0,
    );
  }

  void dispose() {
    cameraService.dispose();
    for (final three.Object3D model in _models.values) {
      model.removeFromParent();
    }
    _models.clear();
    for (final CharacterAnimatorModel animator in _animators.values) {
      animationService.stop(animator: animator);
    }
    _animators.clear();
    _hasVisible = false;
    for (final three.BufferGeometry geometry in _geometries) {
      geometry.dispose();
    }
    _geometries.clear();
    materialService.dispose();
  }

  three.Mesh _pedestalPart({
    required double radius,
    required double height,
    required int color,
    required double top,
  }) {
    final three.BufferGeometry geometry = three.CylinderGeometry(
      radius,
      radius,
      height,
      CharacterPreviewConfig.pedestalSegments,
    );
    _geometries.add(geometry);
    final three.Mesh mesh = three.Mesh(geometry, materialService.toon(color: color));
    mesh.position.y = top - height / 2;
    mesh.receiveShadow = true;
    return mesh;
  }

  void _applyShift({
    required three.ThreeJS threeJs,
    required three.PerspectiveCamera camera,
  }) {
    final double width = threeJs.width;
    final double height = threeJs.height;
    if (width == _viewWidth && height == _viewHeight && _horizontalShift == _appliedShift) {
      return;
    }
    _viewWidth = width;
    _viewHeight = height;
    _appliedShift = _horizontalShift;
    camera.setViewOffset(width, height, -_horizontalShift, 0, width, height);
  }
}
