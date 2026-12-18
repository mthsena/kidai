import 'package:material_ui/material_ui.dart';

import '../../core/env/configs/env_config.dart';
import '../../core/injection/configs/injection_config.dart';
import '../../core/preload/configs/preload_config.dart';
import '../../core/preload/services/preload_message_service.dart';
import '../../core/preload/services/preload_version_service.dart';
import '../../core/preload/widgets/preload_screen_widget.dart';
import '../../core/theme/configs/theme_background_config.dart';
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
  final PreloadMessageService _messageService = injection.get<PreloadMessageService>();

  @override
  void initState() {
    super.initState();
    _messageService.start();
    _versionService.load();
    _boot();
  }

  @override
  void dispose() {
    _messageService.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    await _bootService.boot();
    if (!mounted) {
      return;
    }
    await Future.wait([
      precacheImage(const AssetImage(ThemeBackgroundConfig.login), context),
      precacheImage(const AssetImage(ThemeBackgroundConfig.character), context),
      for (final CharacterSkin skin in CharacterSkin.values) precacheImage(AssetImage(skin.facePath), context),
    ]);
    _bootService.complete();
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: _buildLogin,
        transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PreloadConfig.fadeOut,
        transitionsBuilder: _buildTransition,
      ),
    );
  }

  Widget _buildLogin(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return const AuthLoginScreen();
  }

  Widget _buildTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(opacity: animation, child: child);
  }

  Widget _buildProgress(BuildContext context, Widget? child) {
    return PreloadScreenWidget(
      title: EnvConfig.appTitle,
      progress: _bootService.progress.value,
      message: _messageService.message.value,
      version: _versionService.version.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([_bootService.progress, _messageService.message, _versionService.version]),
        builder: _buildProgress,
      ),
    );
  }
}
