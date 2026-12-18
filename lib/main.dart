import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/injections/app_injection.dart';
import 'app/widgets/app_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  loadAppInjections();
  runApp(const AppWidget());
}
