import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/preload/models/preload_progress_model.dart';
import '../../../core/preload/screens/preload_screen.dart';
import '../../../core/render/services/render_viewer_service.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_skin_model.dart';
import '../models/world_nameplate_model.dart';
import '../models/world_performance_model.dart';
import '../services/world_exit_service.dart';
import '../services/world_scene_service.dart';
import '../widgets/world_exit_confirmation_widget.dart';
import '../widgets/world_exit_widget.dart';
import '../widgets/world_hud_widget.dart';
import '../widgets/world_nameplate_widget.dart';
import '../widgets/world_performance_panel_widget.dart';

class WorldSceneScreen extends StatefulWidget {
  final CharacterSkin skin;
  final String nickname;

  const WorldSceneScreen({
    required this.skin,
    required this.nickname,
    super.key,
  });

  @override
  State<WorldSceneScreen> createState() {
    return _WorldSceneScreenState();
  }
}

class _WorldSceneScreenState extends State<WorldSceneScreen> {
  final WorldExitService _exitService = WorldExitService();
  final WorldSceneService _sceneService = injection.get<WorldSceneService>();
  final LogService _logService = injection.get<LogService>();
  final RenderViewerService _viewerService = injection.get<RenderViewerService>();
  late final three.ThreeJS _threeJs;
  bool _isTransparent = false;
  bool _isEmoteMenuOpen = false;
  final Set<int> _pointers = {};

  @override
  void initState() {
    super.initState();
    _threeJs = three.ThreeJS(
      settings: _sceneService.settings(),
      setup: _setupScene,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const SizedBox.expand(),
    );
  }

  @override
  void dispose() {
    _exitService.dispose();
    _sceneService.dispose();
    _viewerService.dispose(threeJs: _threeJs);
    super.dispose();
  }

  Future<void> _setupScene() async {
    await _sceneService.setup(
      threeJs: _threeJs,
      skin: widget.skin,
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
    _sceneService.toggleRunning();
  }

  void _requestAction(CharacterAnimation action) {
    _sceneService.requestAction(action: action);
    if (!action.isGesture || !_isEmoteMenuOpen) {
      return;
    }
    setState(() {
      _isEmoteMenuOpen = false;
    });
  }

  void _toggleEmotes() {
    setState(() {
      _isEmoteMenuOpen = !_isEmoteMenuOpen;
    });
  }

  Widget _buildHud(BuildContext context, bool isRunning, Widget? child) {
    return WorldHudWidget(
      isRunning: isRunning,
      isTransparent: _isTransparent,
      showDevelopmentButtons: EnvConfig.appEnv == EnvMode.stag,
      onToggleRun: _toggleRun,
      onToggleTransparent: _toggleTransparent,
      isEmoteMenuOpen: _isEmoteMenuOpen,
      onToggleEmotes: _toggleEmotes,
      isPerformanceVisible: _sceneService.performanceVisible,
      onTogglePerformance: _togglePerformance,
      onStickChanged: _changeStick,
      onAction: _requestAction,
      onExitToSelection: _exitToSelection,
    );
  }

  Widget _buildNameplate(BuildContext context, WorldNameplateModel nameplate, Widget? child) {
    return WorldNameplateWidget(nickname: widget.nickname, nameplate: nameplate);
  }

  void _togglePerformance() {
    setState(_sceneService.togglePerformance);
  }

  Widget _buildPerformance(BuildContext context, WorldPerformanceModel performance, Widget? child) {
    if (!_sceneService.performanceVisible) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Align(
          alignment: Alignment.topLeft,
          child: IgnorePointer(
            child: WorldPerformancePanelWidget(performance: performance),
          ),
        ),
      ),
    );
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
    _sceneService.setCameraHeld(held: true);
  }

  void _releaseCamera() {
    if (_pointers.isNotEmpty) {
      return;
    }
    _sceneService.setCameraHeld(held: false);
  }

  void _pointerUp(PointerUpEvent event) {
    _pointers.remove(event.pointer);
    _releaseCamera();
  }

  void _pointerCancel(PointerCancelEvent event) {
    _pointers.remove(event.pointer);
    _releaseCamera();
  }

  Future<void> _exitToSelection() async {
    if (_exitService.remaining.value > 0 || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return const WorldExitConfirmationWidget();
      },
    );
    if (mounted && confirmed == true) {
      _exitService.start(onComplete: _returnToSelection);
    }
  }

  void _returnToSelection() {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _logService.send('world_exit_to_selection');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: _pointerDown,
              onPointerUp: _pointerUp,
              onPointerCancel: _pointerCancel,
              child: _threeJs.build(),
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder<WorldNameplateModel>(
              valueListenable: _sceneService.nameplate,
              builder: _buildNameplate,
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _sceneService.running,
            builder: _buildHud,
          ),
          ValueListenableBuilder<WorldPerformanceModel>(
            valueListenable: _sceneService.performance,
            builder: _buildPerformance,
          ),
          ValueListenableBuilder<int>(
            valueListenable: _exitService.remaining,
            builder: (BuildContext context, int seconds, Widget? child) {
              return WorldExitWidget(seconds: seconds, onCancel: _exitService.cancel);
            },
          ),
          ValueListenableBuilder<PreloadProgressModel>(
            valueListenable: _sceneService.progress,
            builder: (BuildContext context, PreloadProgressModel progress, Widget? child) {
              return PreloadScreen(ready: progress.isComplete, progress: progress);
            },
          ),
        ],
      ),
    );
  }
}
