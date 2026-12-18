import 'package:material_ui/material_ui.dart';

import '../configs/theme_sizes_config.dart';
import '../models/theme_button_variant_model.dart';
import '../models/theme_press_state_model.dart';
import 'theme_glossy_widget.dart';
import 'theme_pressable_widget.dart';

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
        onTap: onPressed,
        child: ThemePressableWidget(
          enabled: true,
          radius: ThemeSizesConfig.touchTarget,
          onPressed: onPressed,
          builder: (BuildContext context, ThemePressStateModel state) {
            return ThemeGlossyWidget(
              color: variant.backgroundOf(enabled: true),
              radius: ThemeSizesConfig.touchTarget,
              depth: ThemeSizesConfig.buttonDepth,
              pressed: state.pressed,
              hovered: state.hovered,
              child: SizedBox.square(
                dimension: ThemeSizesConfig.touchTarget,
                child: Icon(
                  icon,
                  size: ThemeSizesConfig.iconSize,
                  color: variant.foregroundOf(enabled: true),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
