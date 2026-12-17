import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../services/world_camera_service.dart';
import '../services/world_layout_service.dart';
import '../services/world_material_service.dart';
import '../services/world_prop_builder_service.dart';
import '../services/world_scene_service.dart';
import '../services/world_toon_gradient_service.dart';

void loadWorldInjections() {
  injection.registerDependency<WorldSceneService>(() {
    final WorldMaterialService materialService = WorldMaterialService(
      gradientService: WorldToonGradientService(),
    );
    return WorldSceneService(
      logService: injection.get<LogService>(),
      layoutService: WorldLayoutService(),
      materialService: materialService,
      propBuilderService: WorldPropBuilderService(
        materialService: materialService,
      ),
      cameraService: WorldCameraService(),
    );
  });
}
