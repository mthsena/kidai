import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';
import '../models/theme_button_variant_model.dart';

class ThemeButtonWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final ThemeButtonVariant variant;
  final bool enabled;
  final VoidCallback onPressed;

  const ThemeButtonWidget({
    required this.label,
    required this.icon,
    required this.variant,
    required this.enabled,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusMd)),
          boxShadow: [
            BoxShadow(
              color: ThemeColorsConfig.outline,
              offset: Offset(0, ThemeSizesConfig.buttonDepth),
            ),
          ],
        ),
        child: Material(
          color: variant.backgroundOf(enabled: enabled),
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusMd)),
            side: BorderSide(color: ThemeColorsConfig.outline, width: ThemeSizesConfig.borderWidth),
          ),
          child: IgnorePointer(
            ignoring: !enabled,
            child: InkWell(
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ThemeSizesConfig.touchTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ThemeSizesConfig.spaceXl),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: ThemeSizesConfig.iconSize,
                        color: variant.foregroundOf(enabled: enabled),
                      ),
                      const SizedBox(width: ThemeSizesConfig.spaceSm),
                      Text(
                        label,
                        style: ThemeTypographyConfig.label.copyWith(
                          color: variant.foregroundOf(enabled: enabled),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
