import '../../../core/theme/configs/theme_colors_config.dart';
import '../models/style_guide_swatch_model.dart';

abstract final class StyleGuideConfig {
  static const List<StyleGuideSwatchModel> swatches = [
    StyleGuideSwatchModel(name: 'Sol', color: ThemeColorsConfig.primary),
    StyleGuideSwatchModel(name: 'Lagoa', color: ThemeColorsConfig.secondary),
    StyleGuideSwatchModel(name: 'Coral', color: ThemeColorsConfig.coral),
    StyleGuideSwatchModel(name: 'Céu', color: ThemeColorsConfig.sky),
    StyleGuideSwatchModel(name: 'Grama', color: ThemeColorsConfig.grass),
    StyleGuideSwatchModel(name: 'Lilás', color: ThemeColorsConfig.lilac),
    StyleGuideSwatchModel(name: 'Tinta', color: ThemeColorsConfig.ink),
    StyleGuideSwatchModel(name: 'Creme', color: ThemeColorsConfig.surface),
  ];
}
