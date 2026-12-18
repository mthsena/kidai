import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/skin_select_texts_config.dart';

class SkinSelectHeaderWidget extends StatelessWidget {
  final String nickname;
  final bool vip;
  final VoidCallback onBack;
  final VoidCallback onEditNickname;
  final VoidCallback onVip;

  const SkinSelectHeaderWidget({
    required this.nickname,
    required this.vip,
    required this.onBack,
    required this.onEditNickname,
    required this.onVip,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ThemeSizesConfig.spaceMd,
      children: [
        ThemeIconButtonWidget(
          icon: Icons.logout_rounded,
          semanticLabel: SkinSelectTextsConfig.back,
          variant: ThemeButtonVariant.neutral,
          onPressed: onBack,
        ),
        Flexible(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ThemeColorsConfig.glassBorder,
              borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusLg),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ThemeSizesConfig.spaceLg,
                vertical: ThemeSizesConfig.spaceSm,
              ),
              child: Text(
                '${SkinSelectTextsConfig.greeting}, $nickname!',
                style: ThemeTypographyConfig.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        ThemeIconButtonWidget(
          icon: Icons.edit_rounded,
          semanticLabel: SkinSelectTextsConfig.editNickname,
          variant: ThemeButtonVariant.neutral,
          onPressed: onEditNickname,
        ),
        if (vip) ...[
          ThemeIconButtonWidget(
            icon: Icons.workspace_premium_rounded,
            semanticLabel: SkinSelectTextsConfig.vip,
            variant: ThemeButtonVariant.primary,
            onPressed: onVip,
          ),
        ],
      ],
    );
  }
}
