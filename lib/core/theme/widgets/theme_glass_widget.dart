import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';

class ThemeGlassWidget extends StatelessWidget {
  final BorderRadius borderRadius;
  final Widget child;

  const ThemeGlassWidget({
    required this.borderRadius,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: ThemeSizesConfig.glassBlur, sigmaY: ThemeSizesConfig.glassBlur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ThemeColorsConfig.glass,
            borderRadius: borderRadius,
            border: Border.all(color: ThemeColorsConfig.glassBorder, width: ThemeSizesConfig.panelRim),
          ),
          child: child,
        ),
      ),
    );
  }
}
