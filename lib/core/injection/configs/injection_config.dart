import 'package:injector/injector.dart';

import '../../log/services/log_service.dart';

final injection = Injector.appInstance;

void loadInjections() {
  injection.registerSingleton<LogService>(() {
    return LogService();
  });
}
