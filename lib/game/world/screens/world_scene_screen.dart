import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../features/style_guide/widgets/style_guide_panel_widget.dart';
import '../../character/screens/character_preview_screen.dart';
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
    _logService.send('world_hud_pace_changed running=$_isRunning');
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
          Positioned.fill(child: _threeJs.build()),
          WorldHudWidget(
            isRunning: _isRunning,
            showDevelopmentButtons: EnvConfig.appEnv == EnvMode.stag,
            onToggleRun: _toggleRun,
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
