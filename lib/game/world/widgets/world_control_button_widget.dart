import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glossy_widget.dart';

class WorldControlButtonWidget extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final bool active;
  final double size;
  final double iconSize;
  final VoidCallback onPressed;

  const WorldControlButtonWidget({
    required this.icon,
    required this.semanticLabel,
    required this.active,
    required this.size,
    required this.iconSize,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        button: true,
        toggled: active,
        label: semanticLabel,
        excludeSemantics: true,
        child: ThemeGlossyWidget(
          color: active ? ThemeColorsConfig.secondary : ThemeColorsConfig.surface,
          radius: size,
          depth: ThemeSizesConfig.buttonDepth,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(
                dimension: size,
                child: Icon(
                  icon,
                  size: iconSize,
                  color: active ? ThemeColorsConfig.onSecondary : ThemeColorsConfig.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
