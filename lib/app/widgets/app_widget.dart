import 'package:flutter/widgets.dart';

import '../../core/env/configs/env_config.dart';
import '../../core/theme/configs/theme_config.dart';
import '../../game/world/screens/world_scene_screen.dart';
import '../configs/app_route_config.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: EnvConfig.appTitle,
      color: ThemeConfig.primaryColor,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: AppRouteConfig.pageRoute,
      home: const WorldSceneScreen(),
    );
  }
}
