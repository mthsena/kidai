import 'package:flutter/widgets.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/injection/configs/injection_config.dart';
import '../services/world_scene_service.dart';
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
  late final three.ThreeJS _threeJs;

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

  @override
  Widget build(BuildContext context) {
    return _threeJs.build();
  }
}
