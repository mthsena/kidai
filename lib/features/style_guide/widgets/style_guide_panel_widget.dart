import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../configs/style_guide_config.dart';
import '../configs/style_guide_texts_config.dart';
import '../models/style_guide_swatch_model.dart';
import 'style_guide_swatch_widget.dart';

class StyleGuidePanelWidget extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onSamplePressed;

  const StyleGuidePanelWidget({
    required this.onClose,
    required this.onSamplePressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: ThemeSizesConfig.panelMaxWidth),
      child: ThemePanelWidget(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(StyleGuideTextsConfig.title, style: ThemeTypographyConfig.title),
                  ),
                  ThemeIconButtonWidget(
                    icon: Icons.close_rounded,
                    semanticLabel: StyleGuideTextsConfig.close,
                    variant: ThemeButtonVariant.neutral,
                    onPressed: onClose,
                  ),
                ],
              ),
              const SizedBox(height: ThemeSizesConfig.spaceXl),
              const Text(StyleGuideTextsConfig.colors, style: ThemeTypographyConfig.subtitle),
              const SizedBox(height: ThemeSizesConfig.spaceMd),
              Wrap(
                spacing: ThemeSizesConfig.spaceLg,
                runSpacing: ThemeSizesConfig.spaceLg,
                children: [
                  for (final StyleGuideSwatchModel swatch in StyleGuideConfig.swatches)
                    StyleGuideSwatchWidget(name: swatch.name, hex: swatch.hex, color: swatch.color),
                ],
              ),
              const SizedBox(height: ThemeSizesConfig.spaceXl),
              const Text(StyleGuideTextsConfig.typography, style: ThemeTypographyConfig.subtitle),
              const SizedBox(height: ThemeSizesConfig.spaceMd),
              const Text(StyleGuideTextsConfig.titleSample, style: ThemeTypographyConfig.title),
              const Text(StyleGuideTextsConfig.subtitleSample, style: ThemeTypographyConfig.subtitle),
              const Text(StyleGuideTextsConfig.bodySample, style: ThemeTypographyConfig.body),
              const Text(StyleGuideTextsConfig.labelSample, style: ThemeTypographyConfig.label),
              const Text(StyleGuideTextsConfig.captionSample, style: ThemeTypographyConfig.caption),
              const SizedBox(height: ThemeSizesConfig.spaceXl),
              const Text(StyleGuideTextsConfig.buttons, style: ThemeTypographyConfig.subtitle),
              const SizedBox(height: ThemeSizesConfig.spaceMd),
              Wrap(
                spacing: ThemeSizesConfig.spaceMd,
                runSpacing: ThemeSizesConfig.spaceLg,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ThemeButtonWidget(
                    label: StyleGuideTextsConfig.primaryButton,
                    icon: Icons.play_arrow_rounded,
                    variant: ThemeButtonVariant.primary,
                    enabled: true,
                    onPressed: onSamplePressed,
                  ),
                  ThemeButtonWidget(
                    label: StyleGuideTextsConfig.secondaryButton,
                    icon: Icons.explore_rounded,
                    variant: ThemeButtonVariant.secondary,
                    enabled: true,
                    onPressed: onSamplePressed,
                  ),
                  ThemeButtonWidget(
                    label: StyleGuideTextsConfig.neutralButton,
                    icon: Icons.arrow_back_rounded,
                    variant: ThemeButtonVariant.neutral,
                    enabled: true,
                    onPressed: onSamplePressed,
                  ),
                  ThemeButtonWidget(
                    label: StyleGuideTextsConfig.disabledButton,
                    icon: Icons.lock_rounded,
                    variant: ThemeButtonVariant.primary,
                    enabled: false,
                    onPressed: onSamplePressed,
                  ),
                  ThemeIconButtonWidget(
                    icon: Icons.favorite_rounded,
                    semanticLabel: StyleGuideTextsConfig.iconButton,
                    variant: ThemeButtonVariant.primary,
                    onPressed: onSamplePressed,
                  ),
                ],
              ),
              const SizedBox(height: ThemeSizesConfig.spaceXl),
              const Text(StyleGuideTextsConfig.scale, style: ThemeTypographyConfig.subtitle),
              const SizedBox(height: ThemeSizesConfig.spaceSm),
              const Text(StyleGuideTextsConfig.scaleDescription, style: ThemeTypographyConfig.body),
            ],
          ),
        ),
      ),
    );
  }
}
