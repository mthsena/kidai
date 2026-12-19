import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'app/injections/app_injection.dart';
import 'app/widgets/app_widget.dart';
import 'core/injection/configs/injection_config.dart';
import 'core/message/services/message_service.dart';
import 'core/settings/services/settings_service.dart';

Future<void> main() async {
  final WidgetsBinding binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  loadAppInjections();
  runApp(
    AppWidget(
      settings: injection.get<SettingsService>().settings,
      messageService: injection.get<MessageService>(),
    ),
  );
  FlutterNativeSplash.remove();
}
