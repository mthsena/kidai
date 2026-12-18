import '../../core/injection/configs/injection_config.dart';
import '../../core/log/services/log_service.dart';
import '../../core/preload/services/preload_asset_service.dart';
import '../../game/character/injections/character_injection.dart';
import '../../game/world/injections/world_injection.dart';
import '../services/app_boot_service.dart';

void loadAppInjections() {
  loadInjections();
  loadWorldInjections();
  loadCharacterInjections();
  injection.registerSingleton<AppBootService>(() {
    return AppBootService(
      logService: injection.get<LogService>(),
      preloadService: injection.get<PreloadAssetService>(),
    );
  });
}
