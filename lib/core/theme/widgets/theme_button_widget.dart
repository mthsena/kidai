import 'package:material_ui/material_ui.dart';

import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';
import '../models/theme_button_variant_model.dart';
import 'theme_glossy_widget.dart';

class ThemeButtonWidget extends StatelessWidget {
  final String label;
  final ThemeButtonVariant variant;
  final bool enabled;
  final VoidCallback onPressed;

  const ThemeButtonWidget({
    required this.label,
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
      child: ThemeGlossyWidget(
        color: variant.backgroundOf(enabled: enabled),
        radius: ThemeSizesConfig.touchTarget,
        depth: ThemeSizesConfig.buttonDepth,
        child: Material(
          type: MaterialType.transparency,
          child: IgnorePointer(
            ignoring: !enabled,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ThemeSizesConfig.touchTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ThemeSizesConfig.spaceXl),
                  child: Center(
                    heightFactor: 1,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeTypographyConfig.label.copyWith(
                        color: variant.foregroundOf(enabled: enabled),
                      ),
                    ),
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
