import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/world_texts_config.dart';

class WorldExitWidget extends StatelessWidget {
  final int seconds;
  final VoidCallback onCancel;

  const WorldExitWidget({required this.seconds, required this.onCancel, super.key});

  @override
  Widget build(BuildContext context) {
    if (seconds <= 0) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: ThemeSizesConfig.spaceXl),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ThemeColorsConfig.glassBorder,
              borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusXl),
              border: Border.all(color: ThemeColorsConfig.white, width: ThemeSizesConfig.panelRim),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: ThemeSizesConfig.spaceXl),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ThemeSizesConfig.spaceSm,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(WorldTextsConfig.exiting(seconds: seconds), style: ThemeTypographyConfig.subtitle),
                  ),
                  ThemeIconButtonWidget(
                    icon: ThemeIconsConfig.x,
                    semanticLabel: WorldTextsConfig.cancelExit,
                    variant: ThemeButtonVariant.neutral,
                    onPressed: onCancel,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
