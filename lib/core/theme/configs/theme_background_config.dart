import 'package:material_ui/material_ui.dart';

abstract final class ThemeBackgroundConfig {
  static const String loading = 'assets/backgrounds/bg_loading.png';
  static const String login = 'assets/backgrounds/bg_login.png';
  static const String character = 'assets/backgrounds/bg_character.png';
  static const String splash = 'assets/backgrounds/bg_splash.png';
  static const double characterAspect = 1664 / 936;
  static const Offset pedestalPoint = Offset(0.33, 0.775);
  static const Offset pedestalAnchor = Offset(0.5, 0.775);
}
