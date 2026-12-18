import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/preload/screens/preload_screen.dart';
import '../../../core/render/services/render_viewer_service.dart';
import '../../../core/theme/configs/theme_background_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_background_widget.dart';
import '../../../game/character/models/character_animation_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../../../game/character/services/character_preview_service.dart';
import '../configs/animation_review_config.dart';
import '../widgets/animation_review_panel_widget.dart';

class AnimationReviewScreen extends StatefulWidget {
  const AnimationReviewScreen({
    super.key,
  });

  @override
  State<AnimationReviewScreen> createState() {
    return _AnimationReviewScreenState();
  }
}

class _AnimationReviewScreenState extends State<AnimationReviewScreen> {
  static const int renderOrder = 1;
  final CharacterPreviewService _previewService = injection.get<CharacterPreviewService>();
  final LogService _logService = injection.get<LogService>();
  final RenderViewerService _viewerService = injection.get<RenderViewerService>();
  late final three.ThreeJS _threeJs;
  int _skinIndex = 0;
  CharacterAnimation _animation = CharacterAnimation.idle;
  double _speed = AnimationReviewConfig.speeds.first;
  bool _paused = false;
  bool _previewReady = false;

  @override
  void initState() {
    super.initState();
    _threeJs = three.ThreeJS(
      settings: _previewService.settings(),
      setup: _setupScene,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const SizedBox.expand(),
      renderNumber: renderOrder,
    );
    _logService.send('animation_review_opened skins=${CharacterSkin.values.length}');
  }

  @override
  void dispose() {
    _previewService.dispose();
    _viewerService.dispose(threeJs: _threeJs);
    super.dispose();
  }

  CharacterSkin get _skin {
    return CharacterSkin.values[_skinIndex];
  }

  double get _timeScale {
    return _paused ? 0 : _speed;
  }

  Future<void> _setupScene() async {
    await _previewService.setup(
      threeJs: _threeJs,
      skins: CharacterSkin.values,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    );
  }

  void _onSetupComplete() {
    if (!mounted) {
      return;
    }
    setState(() {
      _previewReady = true;
    });
    _replay();
  }

  void _replay() {
    if (!_previewReady) {
      return;
    }
    _previewService.show(skin: _skin);
    _previewService.play(animation: _animation, timeScale: _timeScale);
    _logService.send(
      'animation_review_play skin=${_skin.skinId} clip=${_animation.clipName} speed=$_speed paused=$_paused',
    );
  }

  void _moveSkin(int step) {
    final int count = CharacterSkin.values.length;
    setState(() {
      _skinIndex = (_skinIndex + step + count) % count;
    });
    _replay();
  }

  void _selectAnimation(CharacterAnimation animation) {
    setState(() {
      _animation = animation;
    });
    _replay();
  }

  void _togglePause() {
    setState(() {
      _paused = !_paused;
    });
    _previewService.setTimeScale(timeScale: _timeScale);
  }

  void _selectSpeed(double speed) {
    setState(() {
      _speed = speed;
    });
    _previewService.setTimeScale(timeScale: _timeScale);
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: ThemeBackgroundWidget(
        asset: ThemeBackgroundConfig.character,
        alignment: ThemeBackgroundConfig.pedestal,
        child: Stack(
          children: [
            Positioned.fill(child: _threeJs.build()),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: width * AnimationReviewConfig.panelWidthFactor,
                    child: AnimationReviewPanelWidget(
                      skin: _skin,
                      skinIndex: _skinIndex,
                      skinCount: CharacterSkin.values.length,
                      animation: _animation,
                      paused: _paused,
                      speed: _speed,
                      onPrevious: () {
                        _moveSkin(-1);
                      },
                      onNext: () {
                        _moveSkin(1);
                      },
                      onAnimation: _selectAnimation,
                      onTogglePause: _togglePause,
                      onReplay: _replay,
                      onSpeed: _selectSpeed,
                    ),
                  ),
                ),
              ),
            ),
            PreloadScreen(ready: _previewReady),
          ],
        ),
      ),
    );
  }
}
