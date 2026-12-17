import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/world_texts_config.dart';

class WorldHudWidget extends StatelessWidget {
  final bool isRunning;
  final bool showStyleGuideButton;
  final VoidCallback onToggleRun;
  final VoidCallback onOpenStyleGuide;

  const WorldHudWidget({
    required this.isRunning,
    required this.showStyleGuideButton,
    required this.onToggleRun,
    required this.onOpenStyleGuide,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Stack(
          children: [
            if (showStyleGuideButton) ...[
              Align(
                alignment: Alignment.topRight,
                child: ThemeIconButtonWidget(
                  icon: Icons.palette_rounded,
                  semanticLabel: WorldTextsConfig.openStyleGuide,
                  variant: ThemeButtonVariant.neutral,
                  onPressed: onOpenStyleGuide,
                ),
              ),
            ],
            Align(
              alignment: Alignment.bottomRight,
              child: ThemeButtonWidget(
                label: isRunning ? WorldTextsConfig.run : WorldTextsConfig.walk,
                icon: isRunning ? Icons.directions_run_rounded : Icons.directions_walk_rounded,
                variant: isRunning ? ThemeButtonVariant.secondary : ThemeButtonVariant.primary,
                enabled: true,
                onPressed: onToggleRun,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
