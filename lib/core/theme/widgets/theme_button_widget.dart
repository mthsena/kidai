import 'package:material_ui/material_ui.dart';

import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';
import '../models/theme_button_variant_model.dart';
import '../models/theme_press_state_model.dart';
import 'theme_glossy_widget.dart';
import 'theme_pressable_widget.dart';

class ThemeButtonWidget extends StatelessWidget {
  final String label;
  final ThemeButtonVariant variant;
  final bool enabled;
  final bool busy;
  final VoidCallback onPressed;

  const ThemeButtonWidget({
    required this.label,
    required this.variant,
    required this.enabled,
    required this.busy,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled && !busy,
      label: label,
      excludeSemantics: true,
      onTap: enabled && !busy ? onPressed : null,
      child: ThemePressableWidget(
        enabled: enabled && !busy,
        radius: ThemeSizesConfig.touchTarget,
        onPressed: onPressed,
        builder: (BuildContext context, ThemePressStateModel state) {
          return ThemeGlossyWidget(
            color: variant.backgroundOf(enabled: enabled || busy),
            radius: ThemeSizesConfig.touchTarget,
            depth: ThemeSizesConfig.buttonDepth,
            pressed: state.pressed,
            hovered: state.hovered,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: ThemeSizesConfig.touchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ThemeSizesConfig.spaceXl),
                child: Center(
                  heightFactor: 1,
                  child: busy
                      ? SizedBox.square(
                          dimension: ThemeSizesConfig.iconSize,
                          child: CircularProgressIndicator(
                            strokeWidth: ThemeSizesConfig.borderWidth,
                            color: variant.foregroundOf(enabled: true),
                          ),
                        )
                      : AnimatedDefaultTextStyle(
                          duration: ThemeSizesConfig.motionShort,
                          style: ThemeTypographyConfig.label.copyWith(color: variant.foregroundOf(enabled: enabled)),
                          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
