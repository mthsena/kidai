import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../configs/mood_emoji_config.dart';
import '../configs/mood_texts_config.dart';
import 'mood_emoji_model.dart';

enum MoodCategory {
  smileys(label: MoodTextsConfig.smileys, icon: ThemeIconsConfig.smile),
  animals(label: MoodTextsConfig.animals, icon: ThemeIconsConfig.pawPrint),
  food(label: MoodTextsConfig.food, icon: ThemeIconsConfig.pizza),
  activities(label: MoodTextsConfig.activities, icon: ThemeIconsConfig.volleyball),
  travel(label: MoodTextsConfig.travel, icon: ThemeIconsConfig.car),
  objects(label: MoodTextsConfig.objects, icon: ThemeIconsConfig.lightbulb),
  symbols(label: MoodTextsConfig.symbols, icon: ThemeIconsConfig.heart),
  flags(label: MoodTextsConfig.flags, icon: ThemeIconsConfig.flag);

  final String label;
  final IconData icon;

  const MoodCategory({
    required this.label,
    required this.icon,
  });

  List<MoodEmojiModel> get emojis {
    switch (this) {
      case MoodCategory.smileys:
        return MoodEmojiConfig.smileys;
      case MoodCategory.animals:
        return MoodEmojiConfig.animals;
      case MoodCategory.food:
        return MoodEmojiConfig.food;
      case MoodCategory.activities:
        return MoodEmojiConfig.activities;
      case MoodCategory.travel:
        return MoodEmojiConfig.travel;
      case MoodCategory.objects:
        return MoodEmojiConfig.objects;
      case MoodCategory.symbols:
        return MoodEmojiConfig.symbols;
      case MoodCategory.flags:
        return MoodEmojiConfig.flags;
    }
  }
}
