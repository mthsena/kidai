import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/services/world_footstep_service.dart';

void main() {
  test('conta um passo cada vez que o pé desce até o chão depois de levantar', () {
    final WorldFootstepService service = WorldFootstepService();
    int steps = 0;
    for (final double left in [0.08, 0.2, 0.25, 0.1, 0.08, 0.08, 0.22, 0.09]) {
      steps += service.update(heights: [left, 0.08], active: true);
    }
    expect(steps, 2);
  });

  test('parado ou no ar não conta passos e recomeça ao voltar', () {
    final WorldFootstepService service = WorldFootstepService();
    service.update(heights: [0.08, 0.08], active: true);
    service.update(heights: [0.3, 0.3], active: true);
    expect(service.update(heights: [0.08, 0.08], active: false), 0);
    expect(service.update(heights: [0.08, 0.08], active: true), 0);
  });
}
