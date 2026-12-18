import 'package:material_ui/material_ui.dart';

import '../../theme/configs/theme_sizes_config.dart';

class FadeRoute<T> extends PageRouteBuilder<T> {
  FadeRoute({required Widget screen})
    : super(
        transitionDuration: ThemeSizesConfig.motionLong,
        reverseTransitionDuration: ThemeSizesConfig.motionLong,
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
          return screen;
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
