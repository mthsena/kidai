import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_glass_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/skin_select_texts_config.dart';

class SkinSelectHeaderWidget extends StatelessWidget {
  final String nickname;
  final VoidCallback onEditNickname;

  const SkinSelectHeaderWidget({
    required this.nickname,
    required this.onEditNickname,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ThemeSizesConfig.spaceMd,
      children: [
        ThemeIconButtonWidget(
          icon: ThemeIconsConfig.pencil,
          semanticLabel: SkinSelectTextsConfig.editNickname,
          variant: ThemeButtonVariant.neutral,
          onPressed: onEditNickname,
        ),
        Flexible(
          child: ThemeGlassWidget(
            borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusLg),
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
      ],
    );
  }
}
