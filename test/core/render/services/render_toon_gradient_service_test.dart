import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/render/configs/render_config.dart';
import 'package:skooland/core/render/services/render_toon_gradient_service.dart';

void main() {
  final RenderToonGradientService service = RenderToonGradientService();

  test('gera um texel RGBA opaco em tons de cinza para cada faixa de luz', () {
    final Uint8List texels = service.buildTexels(steps: const [40, 120, 255]);
    expect(texels, Uint8List.fromList([40, 40, 40, 255, 120, 120, 120, 255, 255, 255, 255, 255]));
  });

  test('usa faixas crescentes, da sombra para a luz, na configuração da cena', () {
    const List<int> steps = RenderConfig.toonGradientSteps;
    expect(steps.length, greaterThanOrEqualTo(2));
    for (int index = 1; index < steps.length; index++) {
      expect(steps[index], greaterThan(steps[index - 1]));
    }
    expect(steps.last, RenderToonGradientService.opaqueAlpha);
  });
}
