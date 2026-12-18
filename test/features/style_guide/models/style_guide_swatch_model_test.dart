import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/style_guide/models/style_guide_swatch_model.dart';

void main() {
  test('formata a cor como hexadecimal RGB em maiúsculas', () {
    const StyleGuideSwatchModel swatch = StyleGuideSwatchModel(name: 'Sol', color: Color(0xFFFFC93C));
    expect(swatch.hex, '#FFC93C');
  });
}
