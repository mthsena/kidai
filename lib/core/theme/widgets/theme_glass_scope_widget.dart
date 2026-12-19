import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';

class ThemeGlassScopeWidget extends InheritedWidget {
  final bool blurred;
  final double opacity;

  const ThemeGlassScopeWidget({
    required this.blurred,
    required this.opacity,
    required super.child,
    super.key,
  });

  static bool blurredOf(BuildContext context) {
    final ThemeGlassScopeWidget? scope = context.dependOnInheritedWidgetOfExactType<ThemeGlassScopeWidget>();
    return scope == null || scope.blurred;
  }

  static Color glassOf(BuildContext context) {
    final ThemeGlassScopeWidget? scope = context.dependOnInheritedWidgetOfExactType<ThemeGlassScopeWidget>();
    if (scope == null) {
      return ThemeColorsConfig.glass;
    }
    return ThemeColorsConfig.glass.withValues(alpha: scope.opacity);
  }

  @override
  bool updateShouldNotify(ThemeGlassScopeWidget oldWidget) {
    return blurred != oldWidget.blurred || opacity != oldWidget.opacity;
  }
}
