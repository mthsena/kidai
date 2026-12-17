import 'package:flutter/widgets.dart';

abstract final class AppRouteConfig {
  static PageRoute<T> pageRoute<T>(
    RouteSettings settings,
    WidgetBuilder builder,
  ) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
        return builder(context);
      },
    );
  }
}
