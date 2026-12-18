import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/theme/configs/theme_colors_config.dart';
import 'package:skooland/core/theme/models/theme_button_variant_model.dart';
import 'package:skooland/core/theme/services/theme_contrast_service.dart';

void main() {
  final ThemeContrastService contrastService = ThemeContrastService();

  test('usa cores legíveis em todas as variantes habilitadas', () {
    for (final ThemeButtonVariant variant in ThemeButtonVariant.values) {
      expect(
        contrastService.ratio(
          foreground: variant.foregroundOf(enabled: true),
          background: variant.backgroundOf(enabled: true),
        ),
        greaterThanOrEqualTo(ThemeContrastService.minimumTextRatio),
      );
    }
  });

  test('usa as cores de desabilitado em qualquer variante desabilitada', () {
    for (final ThemeButtonVariant variant in ThemeButtonVariant.values) {
      expect(variant.backgroundOf(enabled: false), ThemeColorsConfig.disabled);
      expect(variant.foregroundOf(enabled: false), ThemeColorsConfig.onDisabled);
    }
  });
}
