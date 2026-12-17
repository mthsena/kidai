import 'package:three_js/three_js.dart' as three;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../models/world_prop_model.dart';
import 'world_camera_service.dart';
import 'world_layout_service.dart';
import 'world_material_service.dart';
import 'world_prop_builder_service.dart';

class WorldSceneService {
  final LogService logService;
  final WorldLayoutService layoutService;
  final WorldMaterialService materialService;
  final WorldPropBuilderService propBuilderService;
  final WorldCameraService cameraService;

  WorldSceneService({
    required this.logService,
    required this.layoutService,
    required this.materialService,
    required this.propBuilderService,
    required this.cameraService,
  });

  three.Settings settings() {
    return three.Settings(
      antialias: true,
      shadowMapType: three.PCFSoftShadowMap,
      colorSpace: three.ColorSpace.linear,
      clearColor: WorldPaletteConfig.sky,
    );
  }

  Future<void> setup({
    required three.ThreeJS threeJs,
    required bool reducedMotion,
  }) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final three.Scene scene = three.Scene();
    final three.PerspectiveCamera camera = cameraService.buildCamera(
      aspect: threeJs.width / threeJs.height,
    );
    threeJs.scene = scene;
    threeJs.camera = camera;
    try {
      scene.background = three.Color.fromHex32(WorldPaletteConfig.sky);
      scene.fog = three.Fog(
        WorldPaletteConfig.fog,
        WorldSceneConfig.fogNear,
        WorldSceneConfig.fogFar,
      );
      _addLights(scene: scene);
      scene.add(propBuilderService.buildGround());
      final List<WorldPropModel> props = layoutService.buildProps();
      for (final WorldPropModel prop in props) {
        scene.add(propBuilderService.buildProp(prop: prop));
      }
      scene.add(propBuilderService.buildAvatarPlaceholder());
      cameraService.attachControls(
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

  void _addLights({
    required three.Scene scene,
  }) {
    scene.add(
      three.HemisphereLight(
        WorldPaletteConfig.sky,
        WorldPaletteConfig.hemisphereGround,
        WorldSceneConfig.hemisphereIntensity,
      ),
    );
    final three.DirectionalLight sun = three.DirectionalLight(
      WorldPaletteConfig.sunlight,
      WorldSceneConfig.sunIntensity,
    );
    sun.position.setValues(
      WorldSceneConfig.sunX,
      WorldSceneConfig.sunY,
      WorldSceneConfig.sunZ,
    );
    sun.castShadow = true;
    final three.LightShadow shadow = sun.shadow!;
    shadow.mapSize.setValues(WorldSceneConfig.shadowMapSize, WorldSceneConfig.shadowMapSize);
    shadow.bias = WorldSceneConfig.shadowBias;
    shadow.normalBias = WorldSceneConfig.shadowNormalBias;
    final three.Camera shadowCamera = shadow.camera!;
    shadowCamera.left = -WorldSceneConfig.shadowExtent;
    shadowCamera.right = WorldSceneConfig.shadowExtent;
    shadowCamera.top = WorldSceneConfig.shadowExtent;
    shadowCamera.bottom = -WorldSceneConfig.shadowExtent;
    shadowCamera.near = WorldSceneConfig.shadowNear;
    shadowCamera.far = WorldSceneConfig.shadowFar;
    shadowCamera.updateProjectionMatrix();
    scene.add(sun);
    scene.add(sun.target);
  }
}
