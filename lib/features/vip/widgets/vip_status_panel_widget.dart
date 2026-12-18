import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';

import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_scroll_panel_widget.dart';
import '../configs/vip_texts_config.dart';

class VipStatusPanelWidget extends StatelessWidget {
  final bool renews;
  final int daysLeft;
  final String untilText;
  final String message;
  final bool busy;
  final VoidCallback onCancel;
  final VoidCallback onRenew;

  const VipStatusPanelWidget({
    required this.renews,
    required this.daysLeft,
    required this.untilText,
    required this.message,
    required this.busy,
    required this.onCancel,
    required this.onRenew,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String unit = daysLeft == 1 ? VipTextsConfig.day : VipTextsConfig.days;
    return ThemeScrollPanelWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeSizesConfig.spaceLg,
        children: [
          const Text(VipTextsConfig.statusTitle, style: ThemeTypographyConfig.title, textAlign: TextAlign.center),
          Text(
            '${renews ? VipTextsConfig.renewsIn : VipTextsConfig.endsIn} $daysLeft $unit',
            style: ThemeTypographyConfig.display,
            textAlign: TextAlign.center,
          ),
          Text(
            '${renews ? VipTextsConfig.renewsOn : VipTextsConfig.endsOn} $untilText.',
            style: ThemeTypographyConfig.body,
            textAlign: TextAlign.center,
          ),
          const Text(VipTextsConfig.price, style: ThemeTypographyConfig.subtitle, textAlign: TextAlign.center),
          if (!renews) ...[
            const Text(VipTextsConfig.canceledNote, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          ],
          if (message.isNotEmpty) ...[
            Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          ],
          ThemeButtonWidget(
            label: renews ? VipTextsConfig.cancel : VipTextsConfig.renew,
            variant: renews ? ThemeButtonVariant.neutral : ThemeButtonVariant.primary,
            enabled: !busy,
            busy: busy,
            onPressed: renews ? onCancel : onRenew,
          ),
          const Text(VipTextsConfig.demoNotice, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
