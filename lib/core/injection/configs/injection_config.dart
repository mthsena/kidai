import 'package:injector/injector.dart';

import '../../log/services/log_service.dart';
import '../../preload/configs/preload_texts_config.dart';
import '../../preload/services/preload_asset_service.dart';
import '../../preload/services/preload_message_service.dart';
import '../../preload/services/preload_version_service.dart';

final injection = Injector.appInstance;

void loadInjections() {
  injection.registerSingleton<LogService>(() {
    return LogService();
  });
  injection.registerSingleton<PreloadAssetService>(() {
    return PreloadAssetService();
  });
  injection.registerSingleton<PreloadVersionService>(() {
    return PreloadVersionService();
  });
  injection.registerDependency<PreloadMessageService>(() {
    return PreloadMessageService(messages: PreloadTextsConfig.messages);
  });
}
