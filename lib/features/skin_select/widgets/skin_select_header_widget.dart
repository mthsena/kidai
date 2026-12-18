import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/skin_select_config.dart';
import '../configs/skin_select_texts_config.dart';

class SkinSelectHeaderWidget extends StatelessWidget {
  final VoidCallback onBack;

  const SkinSelectHeaderWidget({
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle logo = ThemeTypographyConfig.display.copyWith(
      fontSize: SkinSelectConfig.logoFontSize,
      shadows: const [
        Shadow(color: ThemeColorsConfig.white, offset: Offset(0, ThemeSizesConfig.spaceXs / 2), blurRadius: 0),
        Shadow(color: ThemeColorsConfig.shadow, offset: Offset(0, ThemeSizesConfig.spaceXs), blurRadius: 6),
      ],
    );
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
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: SkinSelectTextsConfig.logoSkoo,
                style: logo.copyWith(color: ThemeColorsConfig.secondary),
              ),
              TextSpan(
                text: SkinSelectTextsConfig.logoLand,
                style: logo.copyWith(color: ThemeColorsConfig.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
