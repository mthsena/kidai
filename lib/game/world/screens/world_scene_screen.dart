import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/preload/configs/preload_config.dart';
import '../../../core/preload/models/preload_progress_model.dart';
import '../../../core/preload/services/preload_message_service.dart';
import '../../../core/preload/services/preload_version_service.dart';
import '../../../core/preload/widgets/preload_screen_widget.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../features/style_guide/widgets/style_guide_panel_widget.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_skin_model.dart';
import '../configs/world_texts_config.dart';
import '../models/world_nameplate_model.dart';
import '../models/world_performance_model.dart';
import '../services/world_scene_service.dart';
import '../widgets/world_hud_widget.dart';
import '../widgets/world_nameplate_widget.dart';
import '../widgets/world_performance_panel_widget.dart';
import '../widgets/world_scene_loading_widget.dart';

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
  final WorldSceneService _sceneService = injection.get<WorldSceneService>();
  final LogService _logService = injection.get<LogService>();
  final PreloadMessageService _messageService = injection.get<PreloadMessageService>();
  final PreloadVersionService _versionService = injection.get<PreloadVersionService>();
  late final three.ThreeJS _threeJs;
  bool _isTransparent = false;
  bool _isEmoteMenuOpen = false;
  final Set<int> _pointers = {};
  bool _isStyleGuideOpen = false;

  @override
  void initState() {
    super.initState();
    _messageService.start();
    _threeJs = three.ThreeJS(
      settings: _sceneService.settings(),
      setup: _setupScene,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const WorldSceneLoadingWidget(),
    );
  }

  @override
  void dispose() {
    _messageService.dispose();
    _sceneService.dispose();
    _threeJs.dispose();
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

  Widget _buildPreload(BuildContext context, Widget? child) {
    final PreloadProgressModel progress = _sceneService.progress.value;
    return IgnorePointer(
      ignoring: progress.isComplete,
      child: AnimatedOpacity(
        opacity: progress.isComplete ? 0 : 1,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PreloadConfig.fadeOut,
        child: PreloadScreenWidget(
          title: WorldTextsConfig.sceneTitle,
          progress: progress,
          message: _messageService.message.value,
          version: _versionService.version.value,
        ),
      ),
    );
  }

  Widget _buildHud(BuildContext context, bool isRunning, Widget? child) {
    return ValueListenableBuilder<bool>(
      valueListenable: _sceneService.touring,
      builder: (BuildContext context, bool isTouring, Widget? child) {
        return WorldHudWidget(
          isRunning: isRunning,
          isTransparent: _isTransparent,
          showDevelopmentButtons: EnvConfig.appEnv == EnvMode.stag,
          onToggleRun: _toggleRun,
          onToggleTransparent: _toggleTransparent,
          isEmoteMenuOpen: _isEmoteMenuOpen,
          onToggleEmotes: _toggleEmotes,
          isTouring: isTouring,
          isPerformanceVisible: _sceneService.performanceVisible,
          onToggleTour: _sceneService.toggleTour,
          onTogglePerformance: _togglePerformance,
          onStickChanged: _changeStick,
          onAction: _requestAction,
          onOpenStyleGuide: _openStyleGuide,
          onExitToSelection: _exitToSelection,
        );
      },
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

  void _exitToSelection() {
    _logService.send('world_exit_to_selection');
    Navigator.of(context).pop();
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
          ValueListenableBuilder<WorldPerformanceModel>(
            valueListenable: _sceneService.performance,
            builder: _buildPerformance,
          ),
          ListenableBuilder(
            listenable: Listenable.merge([_sceneService.progress, _messageService.message]),
            builder: _buildPreload,
          ),
        ],
      ),
    );
  }
}
