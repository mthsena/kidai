import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_scroll_panel_widget.dart';
import '../../../core/theme/widgets/theme_text_field_widget.dart';
import '../../auth/configs/auth_config.dart';
import '../configs/vip_texts_config.dart';

class VipNicknamePanelWidget extends StatelessWidget {
  final String currentNickname;
  final bool canChange;
  final String info;
  final TextEditingController controller;
  final String error;
  final String message;
  final bool busy;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  const VipNicknamePanelWidget({
    required this.currentNickname,
    required this.canChange,
    required this.info,
    required this.controller,
    required this.error,
    required this.message,
    required this.busy,
    required this.onChanged,
    required this.onSubmit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ThemeScrollPanelWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeSizesConfig.spaceLg,
        children: [
          const Text(VipTextsConfig.nicknameTitle, style: ThemeTypographyConfig.title, textAlign: TextAlign.center),
          Text(
            '${VipTextsConfig.nicknameCurrent} $currentNickname',
            style: ThemeTypographyConfig.subtitle,
            textAlign: TextAlign.center,
          ),
          Text(info, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          if (canChange) ...[
            ThemeTextFieldWidget(
              controller: controller,
              label: VipTextsConfig.nicknameField,
              icon: ThemeIconsConfig.idCard,
              obscure: false,
              keyboardType: TextInputType.text,
              valid: controller.text.isNotEmpty && error.isEmpty,
              maxLength: AuthConfig.nicknameMaxLength,
              errorText: error,
              onChanged: onChanged,
              onSubmitted: (String value) {
                onSubmit();
              },
            ),
          ],
          if (message.isNotEmpty) ...[
            Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          ],
          if (canChange) ...[
            ThemeButtonWidget(
              label: VipTextsConfig.nicknameSubmit,
              variant: ThemeButtonVariant.secondary,
              enabled: !busy,
              busy: false,
              onPressed: onSubmit,
            ),
          ],
        ],
      ),
    );
  }
}
