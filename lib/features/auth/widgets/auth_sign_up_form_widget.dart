import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_text_field_widget.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';

class AuthSignUpFormWidget extends StatelessWidget {
  final TextEditingController nicknameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String nicknameError;
  final String emailError;
  final String passwordError;
  final CharacterSex sex;
  final String message;
  final bool busy;
  final ValueChanged<String> onNicknameChanged;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<CharacterSex> onSexChanged;
  final VoidCallback onSubmit;

  const AuthSignUpFormWidget({
    required this.nicknameController,
    required this.emailController,
    required this.passwordController,
    required this.nicknameError,
    required this.emailError,
    required this.passwordError,
    required this.sex,
    required this.message,
    required this.busy,
    required this.onNicknameChanged,
    required this.onEmailChanged,
    required this.onPasswordChanged,
    required this.onSexChanged,
    required this.onSubmit,
    super.key,
  });

  bool _valid(TextEditingController controller, String error) {
    return controller.text.isNotEmpty && error.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ThemeSizesConfig.spaceLg,
      children: [
        ThemeTextFieldWidget(
          controller: nicknameController,
          label: AuthTextsConfig.nickname,
          icon: Icons.badge_rounded,
          obscure: false,
          keyboardType: TextInputType.text,
          valid: _valid(nicknameController, nicknameError),
          maxLength: AuthConfig.nicknameMaxLength,
          errorText: nicknameError,
          onChanged: onNicknameChanged,
          onSubmitted: (String value) {
            onSubmit();
          },
        ),
        ThemeTextFieldWidget(
          controller: emailController,
          label: AuthTextsConfig.email,
          icon: Icons.mail_rounded,
          obscure: false,
          keyboardType: TextInputType.emailAddress,
          valid: _valid(emailController, emailError),
          maxLength: AuthConfig.emailMaxLength,
          errorText: emailError,
          onChanged: onEmailChanged,
          onSubmitted: (String value) {
            onSubmit();
          },
        ),
        ThemeTextFieldWidget(
          controller: passwordController,
          label: AuthTextsConfig.password,
          icon: Icons.lock_rounded,
          obscure: true,
          keyboardType: TextInputType.visiblePassword,
          valid: _valid(passwordController, passwordError),
          maxLength: AuthConfig.passwordMaxLength,
          errorText: passwordError,
          onChanged: onPasswordChanged,
          onSubmitted: (String value) {
            onSubmit();
          },
        ),
        Row(
          spacing: ThemeSizesConfig.spaceMd,
          children: [
            for (final CharacterSex option in CharacterSex.values)
              Expanded(
                child: ThemeButtonWidget(
                  label: option.label,
                  variant: option == sex ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                  enabled: true,
                  onPressed: () {
                    onSexChanged(option);
                  },
                ),
              ),
          ],
        ),
        if (message.isNotEmpty) ...[
          Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
        ],
        ThemeButtonWidget(
          label: AuthTextsConfig.signUp,
          variant: ThemeButtonVariant.primary,
          enabled: !busy,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
