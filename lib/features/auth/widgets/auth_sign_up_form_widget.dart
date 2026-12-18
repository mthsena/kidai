import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_text_field_widget.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';
import '../models/auth_document_model.dart';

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
  final Set<AuthDocument> accepted;
  final ValueChanged<AuthDocument> onRead;
  final ValueChanged<AuthDocument> onCheck;
  final ValueChanged<AuthDocument> onUncheck;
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
    required this.accepted,
    required this.onRead,
    required this.onCheck,
    required this.onUncheck,
    required this.onSubmit,
    super.key,
  });

  bool _valid(TextEditingController controller, String error) {
    return controller.text.isNotEmpty && error.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final bool agreed = accepted.containsAll(AuthDocument.values);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ThemeLayoutConfig.gap(context),
      children: [
        ThemeTextFieldWidget(
          controller: nicknameController,
          label: AuthTextsConfig.nickname,
          icon: ThemeIconsConfig.idCard,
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
          icon: ThemeIconsConfig.mail,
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
          icon: ThemeIconsConfig.lock,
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
                  busy: false,
                  onPressed: () {
                    onSexChanged(option);
                  },
                ),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!agreed) const Text(AuthTextsConfig.documentsRequired, style: ThemeTypographyConfig.body),
            for (final AuthDocument document in AuthDocument.values)
              Row(
                children: [
                  Checkbox(
                    semanticLabel: document.title,
                    value: accepted.contains(document),
                    fillColor: const WidgetStatePropertyAll<Color>(ThemeColorsConfig.white),
                    checkColor: ThemeColorsConfig.grass,
                    side: BorderSide(
                      color: accepted.contains(document) ? ThemeColorsConfig.grass : ThemeColorsConfig.outline,
                      width: ThemeSizesConfig.borderWidth,
                    ),
                    onChanged: busy
                        ? null
                        : (bool? checked) {
                            if (checked == true) {
                              onCheck(document);
                            } else {
                              onUncheck(document);
                            }
                          },
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: busy
                          ? null
                          : () {
                              onRead(document);
                            },
                      borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusSm),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: ThemeSizesConfig.touchTarget),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                document.title,
                                style: ThemeTypographyConfig.label,
                              ),
                            ),
                            const Icon(
                              ThemeIconsConfig.chevronRight,
                              color: ThemeColorsConfig.ink,
                              size: ThemeSizesConfig.iconSize,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (message.isNotEmpty) ...[
          Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
        ],
        ThemeButtonWidget(
          label: AuthTextsConfig.signUp,
          variant: ThemeButtonVariant.primary,
          enabled: !busy && agreed,
          busy: busy,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
