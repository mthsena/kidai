import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';

class ThemePanelWidget extends StatelessWidget {
  final Widget child;

  const ThemePanelWidget({
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ThemeColorsConfig.surfaceTranslucent,
        borderRadius: const BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusLg)),
        border: Border.all(color: ThemeColorsConfig.outline, width: ThemeSizesConfig.borderWidth),
        boxShadow: const [
          BoxShadow(
            color: ThemeColorsConfig.outline,
            offset: Offset(0, ThemeSizesConfig.buttonDepth),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: child,
      ),
    );
  }
}
