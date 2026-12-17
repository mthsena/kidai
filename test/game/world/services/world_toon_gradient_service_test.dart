import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/game/world/configs/world_scene_config.dart';
import 'package:kidai/game/world/services/world_toon_gradient_service.dart';

void main() {
  final WorldToonGradientService service = WorldToonGradientService();

  test('gera um texel RGBA opaco em tons de cinza para cada faixa de luz', () {
    final Uint8List texels = service.buildTexels(steps: const [40, 120, 255]);
    expect(texels, Uint8List.fromList([40, 40, 40, 255, 120, 120, 120, 255, 255, 255, 255, 255]));
  });

  test('usa faixas crescentes, da sombra para a luz, na configuração da cena', () {
    const List<int> steps = WorldSceneConfig.toonGradientSteps;
    expect(steps.length, greaterThanOrEqualTo(2));
    for (int index = 1; index < steps.length; index++) {
      expect(steps[index], greaterThan(steps[index - 1]));
    }
    expect(steps.last, WorldToonGradientService.opaqueAlpha);
  });
}
