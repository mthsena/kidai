import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../../../core/render/services/render_toon_gradient_service.dart';
import '../../../core/settings/services/settings_service.dart';
import '../services/character_animation_service.dart';
import '../services/character_load_service.dart';
import '../services/character_model_cache_service.dart';
import '../services/character_model_service.dart';
import '../services/character_preview_service.dart';

void loadCharacterInjections() {
  injection.registerSingleton<CharacterModelCacheService>(() {
    return CharacterModelCacheService(preloadService: injection.get<PreloadAssetService>());
  });
  injection.registerSingleton<CharacterLoadService>(() {
    return CharacterLoadService(
      logService: injection.get<LogService>(),
      preloadService: injection.get<PreloadAssetService>(),
      modelCacheService: injection.get<CharacterModelCacheService>(),
    );
  });
  injection.registerDependency<CharacterPreviewService>(() {
    final RenderMaterialService materialService = RenderMaterialService(
      gradientService: RenderToonGradientService(),
    );
    return CharacterPreviewService(
      logService: injection.get<LogService>(),
      lightingService: RenderLightingService(),
      materialService: materialService,
      cameraService: RenderOrbitCameraService(),
      modelService: CharacterModelService(
        materialService: materialService,
        cacheService: injection.get<CharacterModelCacheService>(),
      ),
      animationService: CharacterAnimationService(),
      settingsService: injection.get<SettingsService>(),
    );
  });
}
