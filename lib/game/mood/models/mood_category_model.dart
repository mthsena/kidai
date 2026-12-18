import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../configs/mood_emoji_config.dart';
import '../configs/mood_texts_config.dart';
import 'mood_emoji_model.dart';

enum MoodCategory {
  smileys(label: MoodTextsConfig.smileys, icon: ThemeIconsConfig.smile),
  gestures(label: MoodTextsConfig.gestures, icon: ThemeIconsConfig.hand),
  game(label: MoodTextsConfig.game, icon: ThemeIconsConfig.gamepad),
  animals(label: MoodTextsConfig.animals, icon: ThemeIconsConfig.pawPrint);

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
      case MoodCategory.gestures:
        return MoodEmojiConfig.gestures;
      case MoodCategory.game:
        return MoodEmojiConfig.game;
      case MoodCategory.animals:
        return MoodEmojiConfig.animals;
    }
  }
}
