import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../configs/world_texts_config.dart';

enum WorldLevel {
  beginner(1, WorldTextsConfig.levelBeginner, ThemeColorsConfig.grass),
  intermediate(2, WorldTextsConfig.levelIntermediate, ThemeColorsConfig.sky),
  advanced(3, WorldTextsConfig.levelAdvanced, ThemeColorsConfig.lilac);

  final int number;
  final String label;
  final Color color;

  const WorldLevel(this.number, this.label, this.color);
}
