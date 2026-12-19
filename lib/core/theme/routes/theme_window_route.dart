import 'package:material_ui/material_ui.dart';

import '../configs/theme_sizes_config.dart';

class ThemeWindowRoute<T> extends PageRouteBuilder<T> {
  ThemeWindowRoute({required Widget window})
    : super(
        opaque: false,
        transitionDuration: ThemeSizesConfig.motionMedium,
        reverseTransitionDuration: ThemeSizesConfig.motionShort,
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
          return window;
        },
        transitionsBuilder:
            (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
              if (MediaQuery.disableAnimationsOf(context)) {
                return child;
              }
              return FadeTransition(opacity: animation, child: child);
            },
      );
}
