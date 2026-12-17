import 'package:material_ui/material_ui.dart';

import 'theme_colors_config.dart';
import 'theme_typography_config.dart';

abstract final class ThemeConfig {
  static ThemeData light() {
    return ThemeData(
      fontFamily: ThemeTypographyConfig.fontFamily,
      colorScheme: const ColorScheme.light(
        primary: ThemeColorsConfig.primary,
        onPrimary: ThemeColorsConfig.onPrimary,
        secondary: ThemeColorsConfig.secondary,
        onSecondary: ThemeColorsConfig.onSecondary,
        surface: ThemeColorsConfig.surface,
        onSurface: ThemeColorsConfig.ink,
        outline: ThemeColorsConfig.outline,
      ),
      textTheme: const TextTheme(
        titleLarge: ThemeTypographyConfig.title,
        titleMedium: ThemeTypographyConfig.subtitle,
        bodyMedium: ThemeTypographyConfig.body,
        labelLarge: ThemeTypographyConfig.label,
        bodySmall: ThemeTypographyConfig.caption,
      ),
    );
  }
}
