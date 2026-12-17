import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/injection/configs/injection_config.dart';
import '../../world/widgets/world_scene_loading_widget.dart';
import '../models/character_body_model.dart';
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
  CharacterBody _body = CharacterBody.male;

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
      initialBody: _body,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    );
  }

  void _onSetupComplete() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _select(CharacterBody body) {
    setState(() {
      _body = body;
    });
    _previewService.show(body: body);
  }

  void _selectMale() {
    _select(CharacterBody.male);
  }

  void _selectFemale() {
    _select(CharacterBody.female);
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
            isMaleSelected: _body == CharacterBody.male,
            onSelectMale: _selectMale,
            onSelectFemale: _selectFemale,
            onBack: _back,
          ),
        ],
      ),
    );
  }
}
