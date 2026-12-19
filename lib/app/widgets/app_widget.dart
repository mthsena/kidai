import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/env/configs/env_config.dart';
import '../../core/message/services/message_service.dart';
import '../../core/message/widgets/message_host_widget.dart';
import '../../core/settings/models/settings_model.dart';
import '../../core/theme/configs/theme_config.dart';
import '../../core/theme/widgets/theme_glass_scope_widget.dart';
import '../../core/theme/widgets/theme_scale_widget.dart';
import '../screens/app_boot_screen.dart';

class AppWidget extends StatelessWidget {
  final ValueListenable<SettingsModel> settings;
  final MessageService messageService;

  const AppWidget({
    required this.settings,
    required this.messageService,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: EnvConfig.appTitle,
      theme: ThemeConfig.light(),
      home: const AppBootScreen(),
      builder: (BuildContext context, Widget? child) {
        return ValueListenableBuilder<SettingsModel>(
          valueListenable: settings,
          child: ThemeScaleWidget(
            child: Stack(
              fit: StackFit.expand,
              children: [
                child ?? const SizedBox.shrink(),
                MessageHostWidget(service: messageService),
              ],
            ),
          ),
          builder: (BuildContext context, SettingsModel value, Widget? scaled) {
            return ThemeGlassScopeWidget(
              blurred: value.glassBlur,
              opacity: value.glassOpacity,
              child: scaled ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
