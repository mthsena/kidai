import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injector/injector.dart';

import '../../audio/services/audio_engine_service.dart';
import '../../audio/services/audio_players_engine_service.dart';
import '../../audio/services/audio_service.dart';
import '../../audio/services/audio_settings_storage_service.dart';
import '../../audio/services/audio_silent_engine_service.dart';

import '../../clock/services/clock_service.dart';
import '../../log/services/log_service.dart';
import '../../message/services/message_service.dart';
import '../../preload/services/preload_asset_service.dart';
import '../../preload/services/preload_cycle_service.dart';
import '../../preload/services/preload_version_service.dart';
import '../../render/services/render_viewer_service.dart';
import '../../settings/services/settings_service.dart';
import '../../settings/services/settings_storage_service.dart';

final injection = Injector.appInstance;

void loadInjections() {
  injection.registerSingleton<LogService>(() {
    return LogService();
  });
  injection.registerSingleton<RenderViewerService>(() {
    return RenderViewerService();
  });
  injection.registerSingleton<ClockService>(() {
    return ClockService();
  });
  injection.registerSingleton<PreloadAssetService>(() {
    return PreloadAssetService();
  });
  injection.registerSingleton<PreloadVersionService>(() {
    return PreloadVersionService();
  });
  injection.registerSingleton<PreloadCycleService>(() {
    return PreloadCycleService();
  });
  injection.registerSingleton<MessageService>(() {
    return MessageService();
  });
  injection.registerSingleton<SettingsService>(() {
    final LogService logService = injection.get<LogService>();
    return SettingsService(
      storageService: SettingsStorageService(
        storage: const FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false)),
        logService: logService,
      ),
      logService: logService,
      isMobile: Platform.isAndroid || Platform.isIOS,
    );
  });
  injection.registerSingleton<AudioService>(() {
    final LogService logService = injection.get<LogService>();
    final AudioEngineService engine = Platform.environment.containsKey('FLUTTER_TEST')
        ? AudioSilentEngineService()
        : AudioPlayersEngineService(logService: logService);
    return AudioService(
      engine: engine,
      storageService: AudioSettingsStorageService(
        storage: const FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false)),
        logService: logService,
      ),
      logService: logService,
      random: math.Random(),
    );
  });
}
