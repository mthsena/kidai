import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';

class StyleGuideSwatchWidget extends StatelessWidget {
  final String name;
  final String hex;
  final Color color;

  const StyleGuideSwatchWidget({
    required this.name,
    required this.hex,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: ThemeSizesConfig.swatchSize,
          height: ThemeSizesConfig.swatchSize,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: ThemeColorsConfig.outline, width: ThemeSizesConfig.borderWidth),
          ),
        ),
        const SizedBox(height: ThemeSizesConfig.spaceXs),
        Text(name, style: ThemeTypographyConfig.label),
        Text(hex, style: ThemeTypographyConfig.caption),
      ],
    );
  }
}
