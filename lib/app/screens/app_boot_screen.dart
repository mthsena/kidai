import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/models/audio_effect_model.dart';
import '../../core/audio/models/audio_track_model.dart';
import '../../core/audio/services/audio_service.dart';
import '../../core/env/configs/env_config.dart';
import '../../core/injection/configs/injection_config.dart';
import '../../core/preload/configs/preload_config.dart';
import '../../core/preload/models/preload_progress_model.dart';
import '../../core/preload/screens/preload_screen.dart';
import '../../core/preload/services/preload_version_service.dart';
import '../../core/settings/services/settings_service.dart';
import '../../core/theme/configs/theme_feedback_config.dart';
import '../../features/animation_review/screens/animation_review_screen.dart';
import '../../features/auth/screens/auth_login_screen.dart';
import '../../game/character/models/character_skin_model.dart';
import '../../game/character/services/character_load_service.dart';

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
  final CharacterLoadService _loadService = injection.get<CharacterLoadService>();
  final PreloadVersionService _versionService = injection.get<PreloadVersionService>();
  final AudioService _audioService = injection.get<AudioService>();
  final SettingsService _settingsService = injection.get<SettingsService>();
  late final AppLifecycleListener _lifecycle;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _versionService.load();
    ThemeFeedbackConfig.onTap = _tapSound;
    _lifecycle = AppLifecycleListener(onHide: _audioService.pause, onShow: _audioService.resume);
    WidgetsBinding.instance.addPostFrameCallback(_open);
  }

  void _tapSound() {
    _audioService.effect(effect: AudioEffect.tap);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _open(Duration timeStamp) async {
    await Future.wait([
      for (final String path in PreloadConfig.backgrounds) precacheImage(AssetImage(path), context),
      _audioService.load(),
      _settingsService.load(),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _opened = true;
    });
    WidgetsBinding.instance.addPostFrameCallback(_removeSplash);
    await _audioService.music(track: AudioTrack.loading);
    await _loadService.boot();
    if (!mounted) {
      return;
    }
    await Future.wait([
      for (final CharacterSkin skin in CharacterSkin.values) precacheImage(AssetImage(skin.facePath), context),
    ]);
    _loadService.complete();
  }

  void _removeSplash(Duration timeStamp) {
    FlutterNativeSplash.remove();
  }

  Widget _buildLoaded(BuildContext context, PreloadProgressModel progress, Widget? child) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (progress.isComplete) ...[
          if (EnvConfig.reviewAnimations) const AnimationReviewScreen() else const AuthLoginScreen(),
        ],
        PreloadScreen(ready: progress.isComplete, progress: progress),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_opened) {
      return const SizedBox.expand();
    }
    return Scaffold(
      body: ValueListenableBuilder<PreloadProgressModel>(
        valueListenable: _loadService.progress,
        builder: _buildLoaded,
      ),
    );
  }
}
