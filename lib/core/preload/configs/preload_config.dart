import '../../theme/configs/theme_background_config.dart';

abstract final class PreloadConfig {
  static const List<String> backgrounds = [
    ThemeBackgroundConfig.loading,
    ThemeBackgroundConfig.login,
    ThemeBackgroundConfig.character,
  ];
  static const Duration frameGap = Duration(milliseconds: 20);
  static const Duration fadeOut = Duration(milliseconds: 450);
  static const double barWidth = 468;
  static const double barHeight = 28;
  static const Duration barShine = Duration(milliseconds: 1400);
  static const Duration messageFade = Duration(milliseconds: 600);
  static const Duration messageInterval = Duration(milliseconds: 3500);
}
