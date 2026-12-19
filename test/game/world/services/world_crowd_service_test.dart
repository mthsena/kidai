import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/preload/services/preload_asset_service.dart';
import 'package:skooland/core/render/services/render_material_service.dart';
import 'package:skooland/core/render/services/render_toon_gradient_service.dart';
import 'package:skooland/game/character/services/character_animation_service.dart';
import 'package:skooland/game/character/services/character_model_cache_service.dart';
import 'package:skooland/game/character/services/character_model_service.dart';
import 'package:skooland/game/world/configs/world_crowd_config.dart';
import 'package:skooland/game/world/services/world_crowd_service.dart';

void main() {
  test('começa sem personagens extras', () {
    final WorldCrowdService service = WorldCrowdService(
      modelService: CharacterModelService(
        materialService: RenderMaterialService(gradientService: RenderToonGradientService()),
        cacheService: CharacterModelCacheService(preloadService: PreloadAssetService()),
      ),
      animationService: CharacterAnimationService(),
    );
    expect(service.count, 0);
    expect(service.resizing, false);
  });

  test('as quantidades de teste começam em zero', () {
    expect(WorldCrowdConfig.counts.first, 0);
    expect(WorldCrowdConfig.counts, [0, 5, 10, 20]);
  });
}
