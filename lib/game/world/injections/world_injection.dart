import '../../../core/audio/services/audio_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../../../core/render/services/render_lighting_service.dart';
import '../../../core/render/services/render_material_service.dart';
import '../../../core/render/services/render_orbit_camera_service.dart';
import '../../../core/render/services/render_toon_gradient_service.dart';
import '../../../core/settings/services/settings_service.dart';
import '../../character/services/character_animation_service.dart';
import '../../character/services/character_model_cache_service.dart';
import '../../character/services/character_model_service.dart';
import '../services/world_avatar_action_service.dart';
import '../services/world_avatar_motion_service.dart';
import '../services/world_contact_shadow_service.dart';
import '../services/world_crowd_service.dart';
import '../services/world_footstep_service.dart';
import '../services/world_input_service.dart';
import '../services/world_layout_service.dart';
import '../services/world_performance_service.dart';
import '../services/world_prop_builder_service.dart';
import '../services/world_quality_service.dart';
import '../services/world_scene_service.dart';
import '../services/world_static_batch_service.dart';

void loadWorldInjections() {
  injection.registerDependency<WorldSceneService>(() {
    final RenderMaterialService materialService = RenderMaterialService(
      gradientService: RenderToonGradientService(),
    );
    final CharacterModelService modelService = CharacterModelService(
      materialService: materialService,
      cacheService: injection.get<CharacterModelCacheService>(),
    );
    final CharacterAnimationService animationService = CharacterAnimationService();
    return WorldSceneService(
      logService: injection.get<LogService>(),
      layoutService: WorldLayoutService(),
      materialService: materialService,
      lightingService: RenderLightingService(),
      propBuilderService: WorldPropBuilderService(
        materialService: materialService,
      ),
      batchService: WorldStaticBatchService(),
      cameraService: RenderOrbitCameraService(),
      modelService: modelService,
      animationService: animationService,
      motionService: WorldAvatarMotionService(),
      actionService: WorldAvatarActionService(),
      preloadService: injection.get<PreloadAssetService>(),
      performanceService: WorldPerformanceService(),
      audioService: injection.get<AudioService>(),
      footstepService: WorldFootstepService(),
      crowdService: WorldCrowdService(modelService: modelService, animationService: animationService),
      inputService: WorldInputService(),
      settingsService: injection.get<SettingsService>(),
      contactShadowService: WorldContactShadowService(),
      qualityService: WorldQualityService(),
    );
  });
}
