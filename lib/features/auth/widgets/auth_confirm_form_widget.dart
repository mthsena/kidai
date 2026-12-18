import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_text_field_widget.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';

class AuthConfirmFormWidget extends StatelessWidget {
  final String email;
  final String demoCode;
  final TextEditingController codeController;
  final String codeError;
  final String message;
  final bool busy;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onConfirm;
  final VoidCallback onResend;
  final VoidCallback onBack;

  const AuthConfirmFormWidget({
    required this.email,
    required this.demoCode,
    required this.codeController,
    required this.codeError,
    required this.message,
    required this.busy,
    required this.onCodeChanged,
    required this.onConfirm,
    required this.onResend,
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ThemeLayoutConfig.gap(context),
      children: [
        const Text(AuthTextsConfig.confirmTitle, style: ThemeTypographyConfig.subtitle, textAlign: TextAlign.center),
        Text(
          '${AuthTextsConfig.confirmSent} $email.',
          style: ThemeTypographyConfig.body,
          textAlign: TextAlign.center,
        ),
        Text(
          '${AuthTextsConfig.demoCode} $demoCode.',
          style: ThemeTypographyConfig.caption,
          textAlign: TextAlign.center,
        ),
        ThemeTextFieldWidget(
          controller: codeController,
          label: AuthTextsConfig.code,
          icon: ThemeIconsConfig.hash,
          obscure: false,
          keyboardType: TextInputType.number,
          valid: codeController.text.isNotEmpty && codeError.isEmpty,
          maxLength: AuthConfig.codeLength,
          errorText: codeError,
          onChanged: onCodeChanged,
          onSubmitted: (String value) {
            onConfirm();
          },
        ),
        if (message.isNotEmpty) ...[
          Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
        ],
        ThemeButtonWidget(
          label: AuthTextsConfig.confirm,
          variant: ThemeButtonVariant.primary,
          enabled: !busy,
          busy: busy,
          onPressed: onConfirm,
        ),
        Row(
          spacing: ThemeSizesConfig.spaceMd,
          children: [
            Expanded(
              child: ThemeButtonWidget(
                label: AuthTextsConfig.back,
                variant: ThemeButtonVariant.neutral,
                enabled: !busy,
                busy: false,
                onPressed: onBack,
              ),
            ),
            Expanded(
              child: ThemeButtonWidget(
                label: AuthTextsConfig.resend,
                variant: ThemeButtonVariant.neutral,
                enabled: !busy,
                busy: false,
                onPressed: onResend,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
