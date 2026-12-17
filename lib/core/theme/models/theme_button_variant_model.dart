import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';

enum ThemeButtonVariant {
  primary,
  secondary,
  neutral;

  Color backgroundOf({
    required bool enabled,
  }) {
    if (!enabled) {
      return ThemeColorsConfig.disabled;
    }
    switch (this) {
      case ThemeButtonVariant.primary:
        return ThemeColorsConfig.primary;
      case ThemeButtonVariant.secondary:
        return ThemeColorsConfig.secondary;
      case ThemeButtonVariant.neutral:
        return ThemeColorsConfig.surface;
    }
  }

  Color foregroundOf({
    required bool enabled,
  }) {
    if (!enabled) {
      return ThemeColorsConfig.onDisabled;
    }
    switch (this) {
      case ThemeButtonVariant.primary:
        return ThemeColorsConfig.onPrimary;
      case ThemeButtonVariant.secondary:
        return ThemeColorsConfig.onSecondary;
      case ThemeButtonVariant.neutral:
        return ThemeColorsConfig.ink;
    }
  }
}
