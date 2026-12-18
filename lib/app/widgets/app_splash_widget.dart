import 'package:material_ui/material_ui.dart';

import '../../core/theme/configs/theme_background_config.dart';
import '../../core/theme/configs/theme_colors_config.dart';

class AppSplashWidget extends StatelessWidget {
  const AppSplashWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: ThemeColorsConfig.splash,
      child: Center(
        child: Image(
          image: AssetImage(ThemeBackgroundConfig.splash),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
