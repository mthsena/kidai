import 'package:material_ui/material_ui.dart';

import '../../core/env/configs/env_config.dart';
import '../../core/injection/configs/injection_config.dart';
import '../../core/preload/configs/preload_config.dart';
import '../../core/preload/models/preload_progress_model.dart';
import '../../core/preload/widgets/preload_screen_widget.dart';
import '../../game/world/screens/world_scene_screen.dart';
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

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await _bootService.boot();
    if (!mounted) {
      return;
    }
    await Future<void>.delayed(
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : PreloadConfig.barFill,
    );
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: _buildWorld,
        transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PreloadConfig.fadeOut,
        transitionsBuilder: _buildTransition,
      ),
    );
  }

  Widget _buildWorld(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return const WorldSceneScreen();
  }

  Widget _buildTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(opacity: animation, child: child);
  }

  Widget _buildProgress(BuildContext context, PreloadProgressModel progress, Widget? child) {
    return PreloadScreenWidget(title: EnvConfig.appTitle, progress: progress);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<PreloadProgressModel>(
        valueListenable: _bootService.progress,
        builder: _buildProgress,
      ),
    );
  }
}
