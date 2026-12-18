import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/injections/app_injection.dart';
import 'app/widgets/app_splash_widget.dart';
import 'app/widgets/app_widget.dart';

Future<void> main() async {
  runApp(const AppSplashWidget());
  await initialize();
  runApp(const AppWidget());
}

Future<void> initialize() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  loadAppInjections();
}
