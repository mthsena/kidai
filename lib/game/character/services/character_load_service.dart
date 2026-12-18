import 'package:flutter/foundation.dart';

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/preload/models/preload_progress_model.dart';
import '../../../core/preload/services/preload_asset_service.dart';
import '../configs/character_texts_config.dart';
import '../models/character_skin_model.dart';
import 'character_model_cache_service.dart';

class CharacterLoadService {
  final LogService logService;
  final PreloadAssetService preloadService;
  final CharacterModelCacheService modelCacheService;
  final ValueNotifier<PreloadProgressModel> progress = ValueNotifier<PreloadProgressModel>(
    const PreloadProgressModel(value: 0, step: CharacterTextsConfig.loadStart),
  );

  CharacterLoadService({
    required this.logService,
    required this.preloadService,
    required this.modelCacheService,
  });

  List<String> get assetPaths {
    return [
      for (final CharacterSkin skin in CharacterSkin.values) skin.assetPath,
    ];
  }

  bool get isComplete {
    return progress.value.isComplete;
  }

  Future<void> boot() async {
    if (isComplete) {
      return;
    }
    final Stopwatch stopwatch = Stopwatch()..start();
    try {
      await preloadService.preload(paths: assetPaths, onProgress: _reportAssets);
      await modelCacheService.prepare(skins: CharacterSkin.values, onProgress: _reportModels);
      progress.value = const PreloadProgressModel(value: 0.95, step: CharacterTextsConfig.loadPortraits);
      logService.send(
        'character_load_complete assets=${preloadService.cachedCount} models=${modelCacheService.preparedCount} '
        'boot_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('character_load_failed boot_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void _reportAssets(int loaded, int total) {
    final double ratio = total == 0 ? 1 : loaded / total;
    progress.value = PreloadProgressModel(value: ratio * 0.3, step: CharacterTextsConfig.loadSkins);
  }

  void _reportModels(int prepared, int total) {
    final double ratio = total == 0 ? 1 : prepared / total;
    progress.value = PreloadProgressModel(value: 0.3 + ratio * 0.65, step: CharacterTextsConfig.loadModels);
  }

  void complete() {
    progress.value = const PreloadProgressModel(value: 1, step: CharacterTextsConfig.loadDone);
  }
}
