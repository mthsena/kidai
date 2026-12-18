import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/app/services/app_boot_service.dart';
import 'package:kidai/core/log/services/log_service.dart';
import 'package:kidai/core/preload/models/preload_progress_model.dart';
import 'package:kidai/core/preload/services/preload_asset_service.dart';
import 'package:kidai/game/character/models/character_skin_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('carrega o jogo como um todo e chega a 100% com progresso crescente', () async {
    final PreloadAssetService preloadService = PreloadAssetService();
    final AppBootService service = AppBootService(logService: LogService(), preloadService: preloadService);
    final List<double> values = [];
    service.progress.addListener(() {
      values.add(service.progress.value.value);
    });
    await service.boot();
    final PreloadProgressModel last = service.progress.value;
    expect(last.isComplete, isTrue);
    expect(preloadService.cachedCount, CharacterSkin.values.length);
    for (int index = 1; index < values.length; index++) {
      expect(values[index], greaterThanOrEqualTo(values[index - 1]));
    }
  });
}
