import 'package:material_ui/material_ui.dart';

import 'theme_sizes_config.dart';

abstract final class ThemeLayoutConfig {
  static const double compactHeight = 480;

  static bool isCompact(BuildContext context) {
    return MediaQuery.sizeOf(context).height < compactHeight;
  }

  static double screenPadding(BuildContext context) {
    return isCompact(context) ? ThemeSizesConfig.spaceLg : ThemeSizesConfig.spaceXl;
  }

  static double gap(BuildContext context) {
    return isCompact(context) ? ThemeSizesConfig.spaceSm : ThemeSizesConfig.spaceLg;
  }

  static double panelPadding(BuildContext context) {
    return isCompact(context) ? ThemeSizesConfig.spaceLg : ThemeSizesConfig.spaceXl;
  }
}
