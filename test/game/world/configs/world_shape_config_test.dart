import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/configs/world_shape_config.dart';
import 'package:skooland/game/world/models/world_prop_model.dart';
import 'package:skooland/game/world/models/world_shape_part_model.dart';

void main() {
  test('define peças com escala positiva para todos os tipos de objeto', () {
    for (final WorldPropKind kind in WorldPropKind.values) {
      final List<WorldShapePartModel> parts = WorldShapeConfig.partsOf(kind: kind);
      expect(parts, isNotEmpty);
      for (final WorldShapePartModel part in parts) {
        expect(part.scaleX, greaterThan(0));
        expect(part.scaleY, greaterThan(0));
        expect(part.scaleZ, greaterThan(0));
        expect(part.y, greaterThanOrEqualTo(0));
      }
    }
  });
}
