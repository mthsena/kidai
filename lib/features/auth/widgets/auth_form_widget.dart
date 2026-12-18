import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../configs/auth_texts_config.dart';
import '../models/auth_mode_model.dart';

class AuthFormWidget extends StatelessWidget {
  final String title;
  final AuthMode mode;
  final bool showTestAccounts;
  final ValueChanged<AuthMode> onModeChanged;
  final Widget child;

  const AuthFormWidget({
    required this.title,
    required this.mode,
    required this.showTestAccounts,
    required this.onModeChanged,
    required this.child,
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
          Text(title, style: ThemeTypographyConfig.title, textAlign: TextAlign.center),
          if (mode != AuthMode.confirm) ...[
            Row(
              spacing: ThemeSizesConfig.spaceMd,
              children: [
                Expanded(
                  child: ThemeButtonWidget(
                    label: AuthTextsConfig.signInTab,
                    variant: mode == AuthMode.signIn ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                    enabled: true,
                    busy: false,
                    onPressed: () {
                      onModeChanged(AuthMode.signIn);
                    },
                  ),
                ),
                Expanded(
                  child: ThemeButtonWidget(
                    label: AuthTextsConfig.signUpTab,
                    variant: mode == AuthMode.signUp ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                    enabled: true,
                    busy: false,
                    onPressed: () {
                      onModeChanged(AuthMode.signUp);
                    },
                  ),
                ),
              ],
            ),
          ],
          child,
          const Text(AuthTextsConfig.demoNotice, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
          if (showTestAccounts && mode == AuthMode.signIn) ...[
            const Text(AuthTextsConfig.testAccounts, style: ThemeTypographyConfig.caption, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
