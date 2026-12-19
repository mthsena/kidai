import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../configs/vip_texts_config.dart';

class VipStatusWindowWidget extends StatelessWidget {
  final bool renews;
  final int daysLeft;
  final String untilText;
  final bool busy;
  final VoidCallback onCancel;
  final VoidCallback onRenew;
  final VoidCallback onClose;

  const VipStatusWindowWidget({
    required this.renews,
    required this.daysLeft,
    required this.untilText,
    required this.busy,
    required this.onCancel,
    required this.onRenew,
    required this.onClose,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String unit = daysLeft == 1 ? VipTextsConfig.day : VipTextsConfig.days;
    return ThemeWindowWidget(
      title: VipTextsConfig.statusTitle,
      closeLabel: VipTextsConfig.closeWindow,
      onClose: onClose,
      tabs: const [],
      bodyHeight: ThemeSizesConfig.windowBodyHeight,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ThemeSizesConfig.spaceMd,
          children: [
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
            const Text(VipTextsConfig.demoNotice, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
      actions: [
        ThemeButtonWidget(
          label: VipTextsConfig.close,
          variant: ThemeButtonVariant.neutral,
          enabled: !busy,
          busy: false,
          onPressed: onClose,
        ),
        ThemeButtonWidget(
          label: renews ? VipTextsConfig.cancel : VipTextsConfig.renew,
          variant: renews ? ThemeButtonVariant.neutral : ThemeButtonVariant.primary,
          enabled: !busy,
          busy: busy,
          onPressed: renews ? onCancel : onRenew,
        ),
      ],
    );
  }
}
