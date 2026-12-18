import 'package:material_ui/material_ui.dart';

import '../screens/preload_screen.dart';

class PreloadRoute<T> extends PageRouteBuilder<T> {
  PreloadRoute({required Widget screen, bool handlesPreload = false})
    : super(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
          if (handlesPreload) {
            return screen;
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              screen,
              const PreloadScreen(ready: true),
            ],
          );
        },
      );
}
