import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../character/configs/character_texts_config.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';
import 'world_joystick_widget.dart';

class WorldHudWidget extends StatelessWidget {
  final bool isRunning;
  final bool isTransparent;
  final bool showDevelopmentButtons;
  final VoidCallback onToggleRun;
  final VoidCallback onToggleTransparent;
  final void Function(double x, double y) onStickChanged;
  final VoidCallback onOpenStyleGuide;
  final VoidCallback onOpenCharacterPreview;

  const WorldHudWidget({
    required this.isRunning,
    required this.isTransparent,
    required this.showDevelopmentButtons,
    required this.onToggleRun,
    required this.onToggleTransparent,
    required this.onStickChanged,
    required this.onOpenStyleGuide,
    required this.onOpenCharacterPreview,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double opacity = isTransparent ? WorldHudConfig.transparentOpacity : 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Wrap(
                spacing: ThemeSizesConfig.spaceMd,
                children: [
                  if (showDevelopmentButtons) ...[
                    ThemeIconButtonWidget(
                      icon: Icons.accessibility_new_rounded,
                      semanticLabel: CharacterTextsConfig.openPreview,
                      variant: ThemeButtonVariant.neutral,
                      onPressed: onOpenCharacterPreview,
                    ),
                    ThemeIconButtonWidget(
                      icon: Icons.palette_rounded,
                      semanticLabel: WorldTextsConfig.openStyleGuide,
                      variant: ThemeButtonVariant.neutral,
                      onPressed: onOpenStyleGuide,
                    ),
                  ],
                  ThemeIconButtonWidget(
                    icon: isTransparent ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    semanticLabel: isTransparent
                        ? WorldTextsConfig.makeControlsVisible
                        : WorldTextsConfig.makeControlsTransparent,
                    variant: ThemeButtonVariant.neutral,
                    onPressed: onToggleTransparent,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Opacity(
                opacity: opacity,
                child: WorldJoystickWidget(onChanged: onStickChanged),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Opacity(
                opacity: opacity,
                child: ThemeButtonWidget(
                  label: isRunning ? WorldTextsConfig.run : WorldTextsConfig.walk,
                  icon: isRunning ? Icons.directions_run_rounded : Icons.directions_walk_rounded,
                  variant: isRunning ? ThemeButtonVariant.secondary : ThemeButtonVariant.primary,
                  enabled: true,
                  onPressed: onToggleRun,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
