import 'package:material_ui/material_ui.dart';

import '../../core/injection/configs/injection_config.dart';
import '../../core/preload/configs/preload_config.dart';
import '../../core/preload/models/preload_progress_model.dart';
import '../../core/preload/screens/preload_screen.dart';
import '../../core/preload/services/preload_version_service.dart';
import '../../features/auth/screens/auth_login_screen.dart';
import '../../game/character/models/character_skin_model.dart';
import '../services/app_boot_service.dart';

class AppBootScreen extends StatefulWidget {
  const AppBootScreen({
    super.key,
  });

  @override
  State<AppBootScreen> createState() {
    return _AppBootScreenState();
  }
}

class _AppBootScreenState extends State<AppBootScreen> {
  final AppBootService _bootService = injection.get<AppBootService>();
  final PreloadVersionService _versionService = injection.get<PreloadVersionService>();

  @override
  void initState() {
    super.initState();
    _versionService.load();
    _boot();
  }

  Future<void> _boot() async {
    await _bootService.boot();
    if (!mounted) {
      return;
    }
    await Future.wait([
      for (final String path in PreloadConfig.backgrounds) precacheImage(AssetImage(path), context),
      for (final CharacterSkin skin in CharacterSkin.values) precacheImage(AssetImage(skin.facePath), context),
    ]);
    if (mounted) {
      _bootService.complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<PreloadProgressModel>(
        valueListenable: _bootService.progress,
        builder: (BuildContext context, PreloadProgressModel progress, Widget? child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              if (progress.isComplete) const AuthLoginScreen() else const SizedBox.expand(),
              PreloadScreen(ready: progress.isComplete, progress: progress),
            ],
          );
        },
      ),
    );
  }
}
