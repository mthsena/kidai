import 'package:flutter/foundation.dart';

import '../../core/log/services/log_service.dart';
import '../../core/notifier/failures/notifier_failure.dart';
import '../../core/preload/models/preload_progress_model.dart';
import '../../core/preload/services/preload_asset_service.dart';
import '../../game/character/models/character_skin_model.dart';
import '../../game/character/services/character_model_cache_service.dart';
import '../configs/app_texts_config.dart';

class AppBootService {
  final LogService logService;
  final PreloadAssetService preloadService;
  final CharacterModelCacheService modelCacheService;
  final ValueNotifier<PreloadProgressModel> progress = ValueNotifier<PreloadProgressModel>(
    const PreloadProgressModel(value: 0, step: AppTextsConfig.bootStart),
  );

  AppBootService({
    required this.logService,
    required this.preloadService,
    required this.modelCacheService,
  });

  List<String> get assetPaths {
    return [
      for (final CharacterSkin skin in CharacterSkin.values) skin.assetPath,
    ];
  }

  Future<void> boot() async {
    final Stopwatch stopwatch = Stopwatch()..start();
    try {
      await preloadService.preload(paths: assetPaths, onProgress: _reportAssets);
      await modelCacheService.prepare(skins: CharacterSkin.values, onProgress: _reportModels);
      progress.value = const PreloadProgressModel(value: 0.95, step: AppTextsConfig.bootPortraits);
      logService.send(
        'app_boot_complete assets=${preloadService.cachedCount} models=${modelCacheService.preparedCount} '
        'boot_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('app_boot_failed boot_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void _reportAssets(int loaded, int total) {
    final double ratio = total == 0 ? 1 : loaded / total;
    progress.value = PreloadProgressModel(value: ratio * 0.3, step: AppTextsConfig.bootSkins);
  }

  void _reportModels(int prepared, int total) {
    final double ratio = total == 0 ? 1 : prepared / total;
    progress.value = PreloadProgressModel(value: 0.3 + ratio * 0.65, step: AppTextsConfig.bootModels);
  }

  void complete() {
    progress.value = const PreloadProgressModel(value: 1, step: AppTextsConfig.bootDone);
  }
}
