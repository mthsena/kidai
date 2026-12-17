import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../configs/character_preview_config.dart';
import '../models/character_body_model.dart';
import 'character_model_service.dart';

class CharacterPreviewService {
  final LogService logService;
  final RenderLightingService lightingService;
  final RenderMaterialService materialService;
  final RenderOrbitCameraService cameraService;
  final CharacterModelService modelService;
  final Map<CharacterBody, three.Object3D> _models = {};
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
    required CharacterBody initialBody,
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
      for (final CharacterBody body in CharacterBody.values) {
        final three.Object3D model = await modelService.load(body: body);
        model.rotation.y = CharacterPreviewConfig.modelRotationY;
        model.visible = body == initialBody;
        _models[body] = model;
        scene.add(model);
      }
      cameraService.attachControls(
        orbit: CharacterPreviewConfig.orbit,
        camera: camera,
        listenableKey: threeJs.globalKey,
        reducedMotion: reducedMotion,
      );
      threeJs.addAnimationEvent((double delta) {
        cameraService.update();
      });
      logService.send(
        'character_preview_ready models=${_models.length} meshes=${modelService.meshCount} '
        'body=${initialBody.modelId} reduced_motion=$reducedMotion setup_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('character_preview_setup_failed setup_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void show({
    required CharacterBody body,
  }) {
    for (final MapEntry<CharacterBody, three.Object3D> entry in _models.entries) {
      entry.value.visible = entry.key == body;
    }
    logService.send('character_preview_body_changed body=${body.modelId}');
  }

  void dispose() {
    cameraService.dispose();
    for (final three.BufferGeometry geometry in _geometries) {
      geometry.dispose();
    }
    _geometries.clear();
    _models.clear();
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
