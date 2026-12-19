import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../configs/vip_texts_config.dart';

class VipOfferWindowWidget extends StatelessWidget {
  final bool guardianStep;
  final bool busy;
  final VoidCallback onSubscribe;
  final VoidCallback onGuardianConfirm;
  final VoidCallback onGuardianBack;
  final VoidCallback onClose;

  const VipOfferWindowWidget({
    required this.guardianStep,
    required this.busy,
    required this.onSubscribe,
    required this.onGuardianConfirm,
    required this.onGuardianBack,
    required this.onClose,
    super.key,
  });

  List<Widget> get _actions {
    if (guardianStep) {
      return [
        ThemeButtonWidget(
          label: VipTextsConfig.guardianBack,
          variant: ThemeButtonVariant.neutral,
          enabled: !busy,
          busy: false,
          onPressed: onGuardianBack,
        ),
        ThemeButtonWidget(
          label: VipTextsConfig.guardianConfirm,
          variant: ThemeButtonVariant.primary,
          enabled: !busy,
          busy: busy,
          onPressed: onGuardianConfirm,
        ),
      ];
    }
    return [
      ThemeButtonWidget(
        label: VipTextsConfig.close,
        variant: ThemeButtonVariant.neutral,
        enabled: !busy,
        busy: false,
        onPressed: onClose,
      ),
      ThemeButtonWidget(
        label: VipTextsConfig.subscribe,
        variant: ThemeButtonVariant.primary,
        enabled: !busy,
        busy: busy,
        onPressed: onSubscribe,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ThemeWindowWidget(
      title: VipTextsConfig.offerTitle,
      closeLabel: VipTextsConfig.closeWindow,
      onClose: onClose,
      tabs: const [],
      bodyHeight: ThemeSizesConfig.windowTallBodyHeight,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ThemeSizesConfig.spaceLg,
          children: [
            if (guardianStep) ...[
              const Text(
                VipTextsConfig.guardianTitle,
                style: ThemeTypographyConfig.subtitle,
                textAlign: TextAlign.center,
              ),
              const Text(VipTextsConfig.guardianBody, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
            ] else ...[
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
            ],
            const Text(VipTextsConfig.price, style: ThemeTypographyConfig.display, textAlign: TextAlign.center),
            const Text(VipTextsConfig.priceNote, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
            const Text(VipTextsConfig.demoNotice, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
      actions: _actions,
    );
  }
}
