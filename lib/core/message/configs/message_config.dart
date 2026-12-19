import 'package:material_ui/material_ui.dart';

import '../../theme/configs/theme_colors_config.dart';
import '../../theme/configs/theme_icons_config.dart';
import '../models/message_kind_model.dart';

abstract final class MessageConfig {
  static const int maxVisible = 3;
  static const int noMessage = -1;
  static const Duration shortDuration = Duration(seconds: 4);
  static const Duration longDuration = Duration(seconds: 6);
  static const double leaveOffset = -0.6;

  static Duration durationOf(MessageKind kind) {
    if (kind == MessageKind.error) {
      return longDuration;
    }
    return shortDuration;
  }

  static IconData iconOf(MessageKind kind) {
    switch (kind) {
      case MessageKind.info:
        return ThemeIconsConfig.info;
      case MessageKind.success:
        return ThemeIconsConfig.circleCheck;
      case MessageKind.error:
        return ThemeIconsConfig.circleAlert;
      case MessageKind.celebration:
        return ThemeIconsConfig.partyPopper;
    }
  }

  static Color colorOf(MessageKind kind) {
    switch (kind) {
      case MessageKind.info:
        return ThemeColorsConfig.secondary;
      case MessageKind.success:
        return ThemeColorsConfig.grass;
      case MessageKind.error:
        return ThemeColorsConfig.coral;
      case MessageKind.celebration:
        return ThemeColorsConfig.primary;
    }
  }
}
