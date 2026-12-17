import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';
import '../models/theme_button_variant_model.dart';

class ThemeIconButtonWidget extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final ThemeButtonVariant variant;
  final VoidCallback onPressed;

  const ThemeIconButtonWidget({
    required this.icon,
    required this.semanticLabel,
    required this.variant,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        button: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ThemeColorsConfig.outline,
                offset: Offset(0, ThemeSizesConfig.buttonDepth),
              ),
            ],
          ),
          child: Material(
            color: variant.backgroundOf(enabled: true),
            clipBehavior: Clip.antiAlias,
            shape: const CircleBorder(
              side: BorderSide(color: ThemeColorsConfig.outline, width: ThemeSizesConfig.borderWidth),
            ),
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: ThemeSizesConfig.touchTarget,
                child: Icon(
                  icon,
                  size: ThemeSizesConfig.iconSize,
                  color: variant.foregroundOf(enabled: true),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
