import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../../core/preload/configs/preload_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../game/character/models/character_animation_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../../../game/character/services/character_preview_service.dart';
import '../../../game/world/screens/world_scene_screen.dart';
import '../../../game/world/widgets/world_scene_loading_widget.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/screens/auth_login_screen.dart';
import '../configs/skin_select_config.dart';
import '../cubits/skin_select_save_cubit.dart';
import '../widgets/skin_select_header_widget.dart';
import '../widgets/skin_select_panel_widget.dart';

class SkinSelectScreen extends StatefulWidget {
  final AuthAccountModel account;

  const SkinSelectScreen({
    required this.account,
    super.key,
  });

  @override
  State<SkinSelectScreen> createState() {
    return _SkinSelectScreenState();
  }
}

class _SkinSelectScreenState extends State<SkinSelectScreen> {
  static const int renderOrder = 1;
  final CharacterPreviewService _previewService = injection.get<CharacterPreviewService>();
  final LogService _logService = injection.get<LogService>();
  final SkinSelectSaveCubit _saveCubit = injection.get<SkinSelectSaveCubit>();
  late final three.ThreeJS _threeJs;
  late final List<CharacterSkin> _skins = CharacterSkin.ofSex(sex: widget.account.sex);
  late AuthAccountModel _account = widget.account;
  late CharacterSkin _selectedSkin = _skins.contains(widget.account.skin) ? widget.account.skin : _skins.first;
  String _message = '';
  bool _busy = false;
  bool _previewReady = false;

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
    _logService.send('skin_select_opened sex=${widget.account.sex.name}');
  }

  @override
  void dispose() {
    _previewService.dispose();
    _threeJs.dispose();
    _saveCubit.close();
    super.dispose();
  }

  Future<void> _setupScene() async {
    await _previewService.setup(
      threeJs: _threeJs,
      skins: _skins,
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
    _refreshPreview();
  }

  void _refreshPreview() {
    if (!_previewReady) {
      return;
    }
    _previewService.show(skin: _selectedSkin);
    _previewService.play(animation: CharacterAnimation.idle);
  }

  void _select(CharacterSkin skin) {
    setState(() {
      _selectedSkin = skin;
      _message = '';
    });
    _refreshPreview();
  }

  void _enter() {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _message = '';
    });
    _saveCubit.save(email: _account.email, skin: _selectedSkin);
  }

  void _onSaved(BuildContext context, NotifierState<AuthAccountModel> state) {
    if (state.status.isPending) {
      return;
    }
    setState(() {
      _busy = false;
      _message = state.status.isFailure ? state.message : '';
    });
    if (!state.status.isSuccess) {
      return;
    }
    _account = state.value;
    _openWorld();
  }

  Future<void> _openWorld() async {
    final AuthAccountModel account = _account;
    _logService.send('skin_select_enter skin=${account.skin.skinId}');
    setState(() {
      _threeJs.visible = false;
    });
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
          return WorldSceneScreen(skin: account.skin, nickname: account.nickname);
        },
        transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PreloadConfig.fadeOut,
        transitionsBuilder: _buildFade,
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _threeJs.visible = true;
    });
    _refreshPreview();
  }

  Future<void> _signOut() async {
    _logService.send('auth_signed_out');
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
          return const AuthLoginScreen();
        },
        transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PreloadConfig.fadeOut,
        transitionsBuilder: _buildFade,
      ),
    );
  }

  Widget _buildFade(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(opacity: animation, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double panelWidth = width * SkinSelectConfig.panelWidthFactor;
    final double previewWidth = width - panelWidth - ThemeSizesConfig.spaceXl;
    _previewService.setHorizontalShift(pixels: previewWidth / 2 - width / 2);
    return NotifierListener<AuthAccountModel>(
      notifier: _saveCubit,
      listener: _onSaved,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: _threeJs.build()),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: SkinSelectHeaderWidget(onBack: _signOut),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: panelWidth,
                        child: SkinSelectPanelWidget(
                          skins: _skins,
                          selectedSkin: _selectedSkin,
                          message: _message,
                          busy: _busy,
                          onSelect: _select,
                          onEnter: _enter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
