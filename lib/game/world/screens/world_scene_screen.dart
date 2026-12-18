import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../features/style_guide/widgets/style_guide_panel_widget.dart';
import '../../character/screens/character_preview_screen.dart';
import '../configs/world_avatar_config.dart';
import '../services/world_scene_service.dart';
import '../widgets/world_hud_widget.dart';
import '../widgets/world_scene_loading_widget.dart';

class WorldSceneScreen extends StatefulWidget {
  const WorldSceneScreen({
    super.key,
  });

  @override
  State<WorldSceneScreen> createState() {
    return _WorldSceneScreenState();
  }
}

class _WorldSceneScreenState extends State<WorldSceneScreen> {
  final WorldSceneService _sceneService = injection.get<WorldSceneService>();
  final LogService _logService = injection.get<LogService>();
  late final three.ThreeJS _threeJs;
  bool _isRunning = false;
  bool _isTransparent = false;
  final Set<int> _pointers = {};
  Offset _tapStart = Offset.zero;
  bool _tapValid = false;
  final Stopwatch _tapClock = Stopwatch();
  bool _isStyleGuideOpen = false;

  @override
  void initState() {
    super.initState();
    _threeJs = three.ThreeJS(
      settings: _sceneService.settings(),
      setup: _setupScene,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const WorldSceneLoadingWidget(),
    );
  }

  @override
  void dispose() {
    _threeJs.dispose();
    _sceneService.dispose();
    super.dispose();
  }

  Future<void> _setupScene() async {
    await _sceneService.setup(
      threeJs: _threeJs,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    );
  }

  void _onSetupComplete() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _toggleRun() {
    setState(() {
      _isRunning = !_isRunning;
    });
    _sceneService.setRunning(running: _isRunning);
    _logService.send('world_hud_pace_changed running=$_isRunning');
  }

  void _toggleTransparent() {
    setState(() {
      _isTransparent = !_isTransparent;
    });
    _logService.send('world_hud_transparency_changed transparent=$_isTransparent');
  }

  void _changeStick(double x, double y) {
    _sceneService.setStick(x: x, y: y);
  }

  void _pointerDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    _tapValid = _pointers.length == 1;
    _tapStart = event.localPosition;
    _tapClock
      ..reset()
      ..start();
  }

  void _pointerMove(PointerMoveEvent event) {
    if ((event.localPosition - _tapStart).distance > WorldAvatarConfig.tapMaxTravel) {
      _tapValid = false;
    }
  }

  void _pointerUp(PointerUpEvent event) {
    _pointers.remove(event.pointer);
    final bool quick = _tapClock.elapsedMilliseconds <= WorldAvatarConfig.tapMaxMilliseconds;
    if (!_tapValid || !quick || _pointers.isNotEmpty || !_sceneService.isReady) {
      _tapValid = false;
      return;
    }
    _tapValid = false;
    _sceneService.tapAt(
      screenX: event.localPosition.dx,
      screenY: event.localPosition.dy,
      width: _threeJs.width,
      height: _threeJs.height,
    );
  }

  void _pointerCancel(PointerCancelEvent event) {
    _pointers.remove(event.pointer);
    _tapValid = false;
  }

  void _openStyleGuide() {
    setState(() {
      _isStyleGuideOpen = true;
    });
    _logService.send('style_guide_opened');
  }

  void _closeStyleGuide() {
    setState(() {
      _isStyleGuideOpen = false;
    });
    _logService.send('style_guide_closed');
  }

  Future<void> _openCharacterPreview() async {
    _logService.send('character_preview_opened');
    setState(() {
      _threeJs.visible = false;
    });
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: _buildCharacterPreview),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _threeJs.visible = true;
    });
    _logService.send('character_preview_closed');
  }

  Widget _buildCharacterPreview(BuildContext context) {
    return const CharacterPreviewScreen();
  }

  void _pressStyleGuideSample() {
    _logService.send('style_guide_sample_pressed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: _pointerDown,
              onPointerMove: _pointerMove,
              onPointerUp: _pointerUp,
              onPointerCancel: _pointerCancel,
              child: _threeJs.build(),
            ),
          ),
          WorldHudWidget(
            isRunning: _isRunning,
            isTransparent: _isTransparent,
            showDevelopmentButtons: EnvConfig.appEnv == EnvMode.stag,
            onToggleRun: _toggleRun,
            onToggleTransparent: _toggleTransparent,
            onStickChanged: _changeStick,
            onOpenStyleGuide: _openStyleGuide,
            onOpenCharacterPreview: _openCharacterPreview,
          ),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : ThemeSizesConfig.motionShort,
            child: _isStyleGuideOpen
                ? SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                        child: StyleGuidePanelWidget(
                          onClose: _closeStyleGuide,
                          onSamplePressed: _pressStyleGuideSample,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
