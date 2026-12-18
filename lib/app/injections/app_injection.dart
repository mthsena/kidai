import '../../core/injection/configs/injection_config.dart';
import '../../core/log/services/log_service.dart';
import '../../core/preload/services/preload_asset_service.dart';
import '../../features/auth/injections/auth_injection.dart';
import '../../features/skin_select/injections/skin_select_injection.dart';
import '../../features/vip/injections/vip_injection.dart';
import '../../game/character/injections/character_injection.dart';
import '../../game/character/services/character_model_cache_service.dart';
import '../../game/world/injections/world_injection.dart';
import '../services/app_boot_service.dart';

void loadAppInjections() {
  loadInjections();
  loadWorldInjections();
  loadCharacterInjections();
  loadAuthInjections();
  loadSkinSelectInjections();
  loadVipInjections();
  injection.registerSingleton<AppBootService>(() {
    return AppBootService(
      logService: injection.get<LogService>(),
      preloadService: injection.get<PreloadAssetService>(),
      modelCacheService: injection.get<CharacterModelCacheService>(),
    );
  });
}
