import 'package:injector/injector.dart';

import '../../log/services/log_service.dart';
import '../../preload/services/preload_asset_service.dart';

final injection = Injector.appInstance;

void loadInjections() {
  injection.registerSingleton<LogService>(() {
    return LogService();
  });
  injection.registerSingleton<PreloadAssetService>(() {
    return PreloadAssetService();
  });
}
