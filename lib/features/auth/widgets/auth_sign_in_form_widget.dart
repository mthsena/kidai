import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_text_field_widget.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';

class AuthSignInFormWidget extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String message;
  final bool busy;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  const AuthSignInFormWidget({
    required this.emailController,
    required this.passwordController,
    required this.message,
    required this.busy,
    required this.onChanged,
    required this.onSubmit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ThemeLayoutConfig.gap(context),
      children: [
        ThemeTextFieldWidget(
          controller: emailController,
          label: AuthTextsConfig.email,
          icon: ThemeIconsConfig.mail,
          obscure: false,
          keyboardType: TextInputType.emailAddress,
          valid: false,
          maxLength: AuthConfig.emailMaxLength,
          errorText: '',
          onChanged: onChanged,
          onSubmitted: (String value) {
            onSubmit();
          },
        ),
        ThemeTextFieldWidget(
          controller: passwordController,
          label: AuthTextsConfig.password,
          icon: ThemeIconsConfig.lock,
          obscure: true,
          keyboardType: TextInputType.visiblePassword,
          valid: false,
          maxLength: AuthConfig.passwordMaxLength,
          errorText: '',
          onChanged: onChanged,
          onSubmitted: (String value) {
            onSubmit();
          },
        ),
        if (message.isNotEmpty) ...[
          Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
        ],
        ThemeButtonWidget(
          label: AuthTextsConfig.signIn,
          variant: ThemeButtonVariant.primary,
          enabled: !busy,
          busy: busy,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
