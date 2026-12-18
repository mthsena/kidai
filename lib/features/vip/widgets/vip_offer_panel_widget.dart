import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../configs/vip_texts_config.dart';

class VipOfferPanelWidget extends StatelessWidget {
  final bool guardianStep;
  final String message;
  final bool busy;
  final VoidCallback onSubscribe;
  final VoidCallback onGuardianConfirm;
  final VoidCallback onGuardianBack;

  const VipOfferPanelWidget({
    required this.guardianStep,
    required this.message,
    required this.busy,
    required this.onSubscribe,
    required this.onGuardianConfirm,
    required this.onGuardianBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ThemePanelWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeLayoutConfig.gap(context),
        children: [
          const Text(VipTextsConfig.offerTitle, style: ThemeTypographyConfig.title, textAlign: TextAlign.center),
          const Text(VipTextsConfig.offerSubtitle, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ThemeSizesConfig.spaceSm,
            children: [
              for (final String benefit in VipTextsConfig.benefits)
                Row(
                  spacing: ThemeSizesConfig.spaceSm,
                  children: [
                    const Icon(
                      ThemeIconsConfig.circleCheck,
                      size: ThemeSizesConfig.iconSize,
                      color: ThemeColorsConfig.secondary,
                    ),
                    Expanded(child: Text(benefit, style: ThemeTypographyConfig.body)),
                  ],
                ),
            ],
          ),
          const Text(VipTextsConfig.price, style: ThemeTypographyConfig.display, textAlign: TextAlign.center),
          const Text(VipTextsConfig.priceNote, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
          if (message.isNotEmpty) ...[
            Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          ],
          if (guardianStep) ...[
            const Text(
              VipTextsConfig.guardianTitle,
              style: ThemeTypographyConfig.subtitle,
              textAlign: TextAlign.center,
            ),
            const Text(VipTextsConfig.guardianBody, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
            ThemeButtonWidget(
              label: VipTextsConfig.guardianConfirm,
              variant: ThemeButtonVariant.primary,
              enabled: !busy,
              busy: busy,
              onPressed: onGuardianConfirm,
            ),
            ThemeButtonWidget(
              label: VipTextsConfig.guardianBack,
              variant: ThemeButtonVariant.neutral,
              enabled: !busy,
              busy: false,
              onPressed: onGuardianBack,
            ),
          ] else ...[
            ThemeButtonWidget(
              label: VipTextsConfig.subscribe,
              variant: ThemeButtonVariant.primary,
              enabled: !busy,
              busy: busy,
              onPressed: onSubscribe,
            ),
          ],
          const Text(VipTextsConfig.demoNotice, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
