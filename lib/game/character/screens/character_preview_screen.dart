import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/injection/configs/injection_config.dart';
import '../../world/widgets/world_scene_loading_widget.dart';
import '../models/character_animation_model.dart';
import '../models/character_skin_model.dart';
import '../services/character_preview_service.dart';
import '../widgets/character_preview_controls_widget.dart';

class CharacterPreviewScreen extends StatefulWidget {
  const CharacterPreviewScreen({
    super.key,
  });

  @override
  State<CharacterPreviewScreen> createState() {
    return _CharacterPreviewScreenState();
  }
}

class _CharacterPreviewScreenState extends State<CharacterPreviewScreen> {
  static const int renderOrder = 1;
  final CharacterPreviewService _previewService = injection.get<CharacterPreviewService>();
  late final three.ThreeJS _threeJs;
  CharacterSkin _skin = CharacterSkin.values.first;

  @override
  void initState() {
    super.initState();
    _threeJs = three.ThreeJS(
      settings: _previewService.settings(),
      setup: _setupScene,
      onSetupComplete: _onSetupComplete,
      loadingWidget: const WorldSceneLoadingWidget(),
      renderNumber: renderOrder,
    );
  }

  @override
  void dispose() {
    _threeJs.dispose();
    _previewService.dispose();
    super.dispose();
  }

  Future<void> _setupScene() async {
    await _previewService.setup(
      threeJs: _threeJs,
      initialSkin: _skin,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    );
  }

  void _onSetupComplete() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _select(CharacterSkin skin) {
    setState(() {
      _skin = skin;
    });
    _previewService.show(skin: skin);
    _previewService.play(animation: CharacterAnimation.idle);
  }

  void _play(CharacterAnimation animation) {
    _previewService.play(animation: animation);
  }

  void _back() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: _threeJs.build()),
          CharacterPreviewControlsWidget(
            selectedSkin: _skin,
            hasAnimations: _previewService.hasAnimations(skin: _skin),
            onSelect: _select,
            onPlay: _play,
            onBack: _back,
          ),
        ],
      ),
    );
  }
}
