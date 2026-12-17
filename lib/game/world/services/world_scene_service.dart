import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../models/world_prop_model.dart';
import 'world_layout_service.dart';
import 'world_prop_builder_service.dart';

class WorldSceneService {
  final LogService logService;
  final WorldLayoutService layoutService;
  final RenderMaterialService materialService;
  final RenderLightingService lightingService;
  final WorldPropBuilderService propBuilderService;
  final RenderOrbitCameraService cameraService;

  WorldSceneService({
    required this.logService,
    required this.layoutService,
    required this.materialService,
    required this.lightingService,
    required this.propBuilderService,
    required this.cameraService,
  });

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
      scene.add(propBuilderService.buildAvatarPlaceholder());
      cameraService.attachControls(
        orbit: WorldSceneConfig.orbit,
        camera: camera,
        listenableKey: threeJs.globalKey,
        reducedMotion: reducedMotion,
      );
      threeJs.addAnimationEvent((double delta) {
        cameraService.update();
      });
      logService.send(
        'world_scene_ready props=${props.length} meshes=${propBuilderService.meshCount} '
        'materials=${materialService.materialCount} reduced_motion=$reducedMotion '
        'viewport=${threeJs.width.round()}x${threeJs.height.round()} setup_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('world_scene_setup_failed setup_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void dispose() {
    cameraService.dispose();
    propBuilderService.dispose();
    materialService.dispose();
  }
}
