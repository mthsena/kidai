import 'package:flutter/foundation.dart';

import '../../core/log/services/log_service.dart';
import '../../core/notifier/failures/notifier_failure.dart';
import '../../core/preload/models/preload_progress_model.dart';
import '../../core/preload/services/preload_asset_service.dart';
import '../../game/character/models/character_skin_model.dart';
import '../configs/app_texts_config.dart';

class AppBootService {
  final LogService logService;
  final PreloadAssetService preloadService;
  final ValueNotifier<PreloadProgressModel> progress = ValueNotifier<PreloadProgressModel>(
    const PreloadProgressModel(value: 0, step: AppTextsConfig.bootStart),
  );

  AppBootService({
    required this.logService,
    required this.preloadService,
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
      progress.value = const PreloadProgressModel(value: 1, step: AppTextsConfig.bootDone);
      logService.send(
        'app_boot_complete assets=${preloadService.cachedCount} boot_ms=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stackTrace) {
      logService.send('app_boot_failed boot_ms=${stopwatch.elapsedMilliseconds} error=$error');
      throw NotifierFailure(error.toString(), stackTrace);
    }
  }

  void _reportAssets(int loaded, int total) {
    final double ratio = total == 0 ? 1 : loaded / total;
    progress.value = PreloadProgressModel(value: ratio * 0.95, step: AppTextsConfig.bootSkins);
  }
}
