import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/preload/services/preload_asset_service.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pré-carrega os arquivos das skins e informa o progresso de cada um', () async {
    final PreloadAssetService service = PreloadAssetService();
    final List<String> paths = [
      for (final CharacterSkin skin in CharacterSkin.values) skin.assetPath,
    ];
    final List<int> steps = [];
    await service.preload(
      paths: paths,
      onProgress: (int loaded, int total) {
        steps.add(loaded);
        expect(total, paths.length);
      },
    );
    expect(steps, [for (int index = 0; index <= paths.length; index++) index]);
    expect(service.cachedCount, paths.length);
    final List<int> first = await service.load(path: paths.first);
    final List<int> again = await service.load(path: paths.first);
    expect(identical(first, again), isTrue);
    expect(first, isNotEmpty);
  });
}
