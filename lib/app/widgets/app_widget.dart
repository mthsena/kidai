import 'package:material_ui/material_ui.dart';

import '../../core/env/configs/env_config.dart';
import '../../core/theme/configs/theme_config.dart';
import '../../core/theme/widgets/theme_scale_widget.dart';
import '../screens/app_boot_screen.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: EnvConfig.appTitle,
      theme: ThemeConfig.light(),
      home: const AppBootScreen(),
      builder: (BuildContext context, Widget? child) {
        return ThemeScaleWidget(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
