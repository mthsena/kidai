import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/log/services/log_service.dart';
import 'package:skooland/core/preload/models/preload_progress_model.dart';
import 'package:skooland/core/preload/services/preload_asset_service.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';
import 'package:skooland/game/character/services/character_load_service.dart';
import 'package:skooland/game/character/services/character_model_cache_service.dart';

void main() {
  testWidgets('carrega arquivos e monta os modelos de todas as skins, com progresso crescente até 100%', (
    WidgetTester tester,
  ) async {
    final PreloadAssetService preloadService = PreloadAssetService();
    final CharacterModelCacheService cacheService = CharacterModelCacheService(preloadService: preloadService);
    final CharacterLoadService service = CharacterLoadService(
      logService: LogService(),
      preloadService: preloadService,
      modelCacheService: cacheService,
    );
    final List<double> values = [];
    service.progress.addListener(() {
      values.add(service.progress.value.value);
    });
    await tester.runAsync(service.boot);
    service.complete();
    final PreloadProgressModel last = service.progress.value;
    expect(last.isComplete, isTrue);
    expect(preloadService.cachedCount, CharacterSkin.values.length);
    expect(cacheService.preparedCount, CharacterSkin.values.length);
    await tester.runAsync(service.boot);
    expect(service.progress.value.isComplete, isTrue);
    for (int index = 1; index < values.length; index++) {
      expect(values[index], greaterThanOrEqualTo(values[index - 1]));
    }
  });
}
