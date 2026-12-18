import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/clock/services/clock_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../../core/preload/models/preload_progress_model.dart';
import '../../../core/preload/routes/preload_route.dart';
import '../../../core/preload/screens/preload_screen.dart';
import '../../../core/render/services/render_viewer_service.dart';
import '../../../core/theme/configs/theme_background_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_background_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../../game/character/models/character_animation_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../../../game/character/services/character_load_service.dart';
import '../../../game/character/services/character_preview_service.dart';
import '../../../game/world/screens/world_scene_screen.dart';
import '../../auth/configs/auth_texts_config.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/repositories/auth_account_repository.dart';
import '../../auth/screens/auth_login_screen.dart';
import '../../auth/services/auth_vip_service.dart';
import '../../vip/screens/vip_nickname_screen.dart';
import '../../vip/screens/vip_screen.dart';
import '../configs/skin_select_config.dart';
import '../configs/skin_select_texts_config.dart';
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
  final RenderViewerService _viewerService = injection.get<RenderViewerService>();
  final SkinSelectSaveCubit _saveCubit = injection.get<SkinSelectSaveCubit>();
  final AuthVipService _vipService = injection.get<AuthVipService>();
  final ClockService _clockService = injection.get<ClockService>();
  final CharacterLoadService _loadService = injection.get<CharacterLoadService>();
  final AuthAccountRepository _repository = injection.get<AuthAccountRepository>();
  late final three.ThreeJS _threeJs;
  late final List<CharacterSkin> _skins = CharacterSkin.ofSex(sex: widget.account.sex);
  late AuthAccountModel _account = widget.account;
  late CharacterSkin _selectedSkin = _skins.contains(widget.account.skin) ? widget.account.skin : _skins.first;
  String _message = '';
  bool _busy = false;
  bool _previewReady = false;
  int _visit = 0;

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
    _logService.send('skin_select_opened sex=${widget.account.sex.name}');
  }

  @override
  void dispose() {
    _previewService.dispose();
    _viewerService.dispose(threeJs: _threeJs);
    _saveCubit.close();
    super.dispose();
  }

  Future<void> _setupScene() async {
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    await _loadGame();
    await _previewService.setup(
      threeJs: _threeJs,
      skins: _skins,
      reducedMotion: reducedMotion,
    );
  }

  Future<void> _loadGame() async {
    if (_loadService.isComplete) {
      return;
    }
    await _loadService.boot();
    if (!mounted) {
      return;
    }
    await Future.wait([
      for (final CharacterSkin skin in CharacterSkin.values) precacheImage(AssetImage(skin.facePath), context),
    ]);
    _loadService.complete();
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
    _previewService.play(animation: CharacterAnimation.idle, timeScale: 1);
  }

  List<CharacterSkin> _lockedSkins() {
    final DateTime now = _clockService.now();
    return _skins.where((CharacterSkin skin) {
      return !_vipService.canUse(account: _account, skin: skin, now: now);
    }).toList();
  }

  void _select(CharacterSkin skin) {
    if (_lockedSkins().contains(skin)) {
      setState(() {
        _message = AuthTextsConfig.skinVipRequired;
      });
      return;
    }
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
      PreloadRoute<void>(
        screen: WorldSceneScreen(
          skin: account.skin,
          nickname: account.nickname,
          mood: account.mood,
          moodTone: account.moodTone,
          onMoodChanged: _saveMood,
        ),
        handlesPreload: true,
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _visit++;
      _threeJs.visible = true;
    });
    _refreshPreview();
  }

  Future<void> _saveMood(String mood, int moodTone) async {
    try {
      _account = await _repository.saveMood(email: _account.email, mood: mood, moodTone: moodTone);
    } on NotifierFailure catch (failure) {
      _logService.send('skin_select_mood_save_failed error=${failure.message}');
    }
  }

  Future<void> _openVip() async {
    await _openAccountScreen(screen: VipScreen(account: _account));
  }

  Future<void> _editNickname() async {
    if (!_vipService.isActive(account: _account, now: _clockService.now())) {
      await _openVip();
      return;
    }
    await _openAccountScreen(screen: VipNicknameScreen(account: _account));
  }

  Future<void> _openAccountScreen({
    required Widget screen,
  }) async {
    final AuthAccountModel? result = await Navigator.of(context).push<AuthAccountModel>(
      PreloadRoute<AuthAccountModel>(screen: screen),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _visit++;
      if (result == null) {
        return;
      }
      _account = result;
      _message = '';
      if (_lockedSkins().contains(_selectedSkin)) {
        _selectedSkin = result.skin;
      }
    });
    _refreshPreview();
  }

  Future<void> _signOut() async {
    _logService.send('auth_signed_out');
    await Navigator.of(context).pushReplacement(
      PreloadRoute<void>(screen: const AuthLoginScreen()),
    );
  }

  Widget _buildPreload(BuildContext context, PreloadProgressModel progress, Widget? child) {
    if (_visit > 0 || progress.isComplete && _previewReady) {
      return PreloadScreen(key: ValueKey<int>(_visit), ready: _previewReady);
    }
    return PreloadScreen(key: ValueKey<int>(_visit), ready: _previewReady, progress: progress);
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double panelWidth = width * SkinSelectConfig.panelWidthFactor;
    final double padding = ThemeLayoutConfig.screenPadding(context);
    return NotifierListener<AuthAccountModel>(
      notifier: _saveCubit,
      listener: _onSaved,
      child: Scaffold(
        body: ThemeBackgroundWidget(
          asset: ThemeBackgroundConfig.character,
          alignment: ThemeBackgroundConfig.pedestal,
          child: Stack(
            children: [
              Positioned.fill(child: _threeJs.build()),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: width - panelWidth - padding * 3,
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: SkinSelectHeaderWidget(
                              nickname: _account.nickname,
                              vip: _vipService.isActive(account: _account, now: _clockService.now()),
                              onEditNickname: _editNickname,
                              onVip: _openVip,
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: panelWidth,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: ThemeSizesConfig.spaceMd,
                            children: [
                              Expanded(
                                child: Center(
                                  child: SkinSelectPanelWidget(
                                    skins: _skins,
                                    selectedSkin: _selectedSkin,
                                    lockedSkins: _lockedSkins(),
                                    message: _message,
                                    busy: _busy,
                                    onSelect: _select,
                                    onEnter: _enter,
                                  ),
                                ),
                              ),
                              ThemeIconButtonWidget(
                                icon: ThemeIconsConfig.logOut,
                                semanticLabel: SkinSelectTextsConfig.back,
                                variant: ThemeButtonVariant.neutral,
                                onPressed: _signOut,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ValueListenableBuilder<PreloadProgressModel>(
                valueListenable: _loadService.progress,
                builder: _buildPreload,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
