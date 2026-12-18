import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_glass_widget.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';

class WorldExitConfirmationWidget extends StatelessWidget {
  const WorldExitConfirmationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: WorldHudConfig.dialogMaxWidth),
            child: ThemeGlassWidget(
              borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusXl),
              child: Padding(
                padding: const EdgeInsets.all(ThemeSizesConfig.spaceLg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: ThemeSizesConfig.spaceLg,
                  children: [
                    const Text(
                      WorldTextsConfig.exitQuestion,
                      style: ThemeTypographyConfig.subtitle,
                      textAlign: TextAlign.center,
                    ),
                    Row(
                      spacing: ThemeSizesConfig.spaceMd,
                      children: [
                        Expanded(
                          child: ThemeButtonWidget(
                            label: WorldTextsConfig.exitNo,
                            variant: ThemeButtonVariant.neutral,
                            enabled: true,
                            busy: false,
                            onPressed: () {
                              Navigator.of(context).pop(false);
                            },
                          ),
                        ),
                        Expanded(
                          child: ThemeButtonWidget(
                            label: WorldTextsConfig.exitYes,
                            variant: ThemeButtonVariant.primary,
                            enabled: true,
                            busy: false,
                            onPressed: () {
                              Navigator.of(context).pop(true);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
