import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_colors_config.dart';
import 'package:skooland/core/theme/services/theme_contrast_service.dart';

void main() {
  final ThemeContrastService service = ThemeContrastService();

  test('calcula o contraste máximo entre preto e branco', () {
    expect(
      service.ratio(foreground: const Color(0xFF000000), background: const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
  });

  test('garante contraste mínimo de texto comum nos pares do tema', () {
    const List<List<Color>> pairs = [
      [ThemeColorsConfig.ink, ThemeColorsConfig.surface],
      [ThemeColorsConfig.inkSoft, ThemeColorsConfig.surface],
      [ThemeColorsConfig.onPrimary, ThemeColorsConfig.primary],
      [ThemeColorsConfig.onSecondary, ThemeColorsConfig.secondary],
    ];
    for (final List<Color> pair in pairs) {
      expect(
        service.ratio(foreground: pair.first, background: pair.last),
        greaterThanOrEqualTo(ThemeContrastService.minimumTextRatio),
      );
    }
  });

  test('garante contraste mínimo de texto grande no botão desabilitado', () {
    expect(
      service.ratio(foreground: ThemeColorsConfig.onDisabled, background: ThemeColorsConfig.disabled),
      greaterThanOrEqualTo(ThemeContrastService.minimumLargeTextRatio),
    );
  });
}
