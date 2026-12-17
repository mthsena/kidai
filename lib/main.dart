import 'package:flutter/widgets.dart';

import 'app/injections/app_injection.dart';
import 'app/widgets/app_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  loadAppInjections();
  runApp(const AppWidget());
}
