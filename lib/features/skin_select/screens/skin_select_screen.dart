import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/audio/models/audio_track_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/clock/services/clock_service.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/message/configs/message_config.dart';
import '../../../core/message/services/message_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../core/notifier/models/notifier_state.dart';
import '../../../core/notifier/widgets/notifier_listener.dart';
import '../../../core/preload/routes/fade_route.dart';
import '../../../core/preload/routes/ready_route.dart';
import '../../../core/render/services/render_viewer_service.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/routes/theme_window_route.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../../core/theme/widgets/theme_stage_background_widget.dart';
import '../../../game/character/models/character_animation_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../../../game/character/services/character_preview_service.dart';
import '../../../game/mood/configs/mood_config.dart';
import '../../../game/world/screens/world_scene_screen.dart';
import '../../../game/world/widgets/world_exit_confirmation_widget.dart';
import '../../auth/configs/auth_texts_config.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/repositories/auth_account_repository.dart';
import '../../auth/screens/auth_login_screen.dart';
import '../../auth/services/auth_vip_service.dart';
import '../../vip/widgets/vip_nickname_window_widget.dart';
import '../../vip/widgets/vip_window_widget.dart';
import '../configs/skin_select_config.dart';
import '../configs/skin_select_texts_config.dart';
import '../cubits/skin_select_save_cubit.dart';
import '../widgets/skin_select_arrow_widget.dart';
import '../widgets/skin_select_header_widget.dart';
import '../widgets/skin_select_list_widget.dart';

class SkinSelectScreen extends StatefulWidget {
  final AuthAccountModel account;
  final VoidCallback onReady;

  const SkinSelectScreen({
    required this.account,
    required this.onReady,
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
  final MessageService _messageService = injection.get<MessageService>();
  final LogService _logService = injection.get<LogService>();
  final AudioService _audioService = injection.get<AudioService>();
  final RenderViewerService _viewerService = injection.get<RenderViewerService>();
  final SkinSelectSaveCubit _saveCubit = injection.get<SkinSelectSaveCubit>();
  final AuthVipService _vipService = injection.get<AuthVipService>();
  final ClockService _clockService = injection.get<ClockService>();
  final AuthAccountRepository _repository = injection.get<AuthAccountRepository>();
  late final three.ThreeJS _threeJs;
  late final List<CharacterSkin> _skins = CharacterSkin.ofSex(sex: widget.account.sex);
  late AuthAccountModel _account = widget.account;
  late CharacterSkin _selectedSkin = _skins.contains(widget.account.skin) ? widget.account.skin : _skins.first;
  int _lockedMessage = MessageConfig.noMessage;
  bool _busy = false;
  bool _previewReady = false;
  bool _isListOpen = false;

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
    await _previewService.setup(
      threeJs: _threeJs,
      skins: _skins,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
      orbitControls: false,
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
    _audioService.music(track: AudioTrack.character);
    widget.onReady();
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
    setState(() {
      _selectedSkin = skin;
    });
    _showLocked();
    _refreshPreview();
  }

  void _showLocked() {
    _messageService.dismiss(id: _lockedMessage);
    if (!_lockedSkins().contains(_selectedSkin)) {
      return;
    }
    _lockedMessage = _messageService.info(text: AuthTextsConfig.skinVipRequired);
  }

  int get _index {
    return _skins.indexOf(_selectedSkin);
  }

  void _step(int delta) {
    final int index = _index + delta;
    if (_busy || index < 0 || index >= _skins.length) {
      return;
    }
    _select(_skins[index]);
  }

  void _previous() {
    _step(-1);
  }

  void _next() {
    _step(1);
  }

  void _rotate(DragUpdateDetails details) {
    _previewService.rotate(dragDelta: details.delta.dx);
  }

  void _openList() {
    setState(() {
      _isListOpen = true;
    });
  }

  void _closeList() {
    setState(() {
      _isListOpen = false;
    });
  }

  void _choose(CharacterSkin skin) {
    _closeList();
    _select(skin);
  }

  void _enter() {
    if (_busy) {
      return;
    }
    if (_lockedSkins().contains(_selectedSkin)) {
      _openVip();
      return;
    }
    setState(() {
      _busy = true;
    });
    _saveCubit.save(email: _account.email, skin: _selectedSkin);
  }

  void _onSaved(BuildContext context, NotifierState<AuthAccountModel> state) {
    if (state.status.isPending) {
      return;
    }
    if (!state.status.isSuccess) {
      setState(() {
        _busy = false;
      });
      _messageService.error(text: state.message);
      return;
    }
    _account = state.value;
    _openWorld();
  }

  Future<void> _openWorld() async {
    final AuthAccountModel account = _account;
    _logService.send('skin_select_enter skin=${account.skin.skinId}');
    _viewerService.pause(threeJs: _threeJs);
    final ReadyRoute<void> route = ReadyRoute<void>(
      builder: (VoidCallback onReady) {
        return WorldSceneScreen(
          skin: account.skin,
          nickname: account.nickname,
          moods: account.moods,
          moodLimit: _vipService.isActive(account: account, now: _clockService.now())
              ? MoodConfig.vipMoods
              : MoodConfig.freeMoods,
          moodTone: account.moodTone,
          onMoodChanged: _saveMood,
          onReady: onReady,
        );
      },
    );
    final Future<void> closed = Navigator.of(context).push(route);
    await route.shown;
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
    });
    await closed;
    if (!mounted) {
      return;
    }
    await _audioService.music(track: AudioTrack.character);
    _viewerService.resume(threeJs: _threeJs);
    _refreshPreview();
  }

  Future<void> _saveMood(List<String> moods, int moodTone) async {
    try {
      _account = await _repository.saveMood(email: _account.email, moods: moods, moodTone: moodTone);
    } on NotifierFailure catch (failure) {
      _logService.send('skin_select_mood_save_failed error=${failure.message}');
    }
  }

  Future<void> _openVip() async {
    await _openAccountWindow(window: VipWindowWidget(account: _account));
  }

  Future<void> _editNickname() async {
    if (!_vipService.isActive(account: _account, now: _clockService.now())) {
      await _openVip();
      return;
    }
    await _openAccountWindow(window: VipNicknameWindowWidget(account: _account));
  }

  Future<void> _openAccountWindow({
    required Widget window,
  }) async {
    final AuthAccountModel? result = await Navigator.of(context).push<AuthAccountModel>(
      ThemeWindowRoute<AuthAccountModel>(window: window),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      if (result == null) {
        return;
      }
      _account = result;
      if (_lockedSkins().contains(_selectedSkin)) {
        _selectedSkin = result.skin;
      }
    });
    _refreshPreview();
  }

  Future<void> _signOut() async {
    if (_busy || _isListOpen) {
      return;
    }
    final bool? confirmed = await Navigator.of(
      context,
    ).push<bool>(ThemeWindowRoute<bool>(window: const WorldExitConfirmationWidget()));
    if (!mounted || confirmed != true) {
      return;
    }
    _logService.send('auth_signed_out');
    await Navigator.of(context).pushReplacement(
      FadeRoute<void>(screen: const AuthLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NotifierListener<AuthAccountModel>(
      notifier: _saveCubit,
      listener: _onSaved,
      child: Scaffold(
        body: ThemeStageBackgroundWidget(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: _rotate,
                  child: _threeJs.build(),
                ),
              ),
              Align(
                alignment: const Alignment(-SkinSelectConfig.arrowSpread, SkinSelectConfig.arrowHeight),
                child: SkinSelectArrowWidget(
                  icon: ThemeIconsConfig.chevronLeft,
                  semanticLabel: SkinSelectTextsConfig.previous,
                  visible: _index > 0,
                  onPressed: _previous,
                ),
              ),
              Align(
                alignment: const Alignment(SkinSelectConfig.arrowSpread, SkinSelectConfig.arrowHeight),
                child: SkinSelectArrowWidget(
                  icon: ThemeIconsConfig.chevronRight,
                  semanticLabel: SkinSelectTextsConfig.next,
                  visible: _index < _skins.length - 1,
                  onPressed: _next,
                ),
              ),
              SafeArea(
                top: false,
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: SkinSelectHeaderWidget(
                          nickname: _account.nickname,
                          onEditNickname: _editNickname,
                        ),
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ThemeSizesConfig.spaceMd,
                          children: [
                            if (_vipService.isActive(account: _account, now: _clockService.now())) ...[
                              ThemeIconButtonWidget(
                                icon: ThemeIconsConfig.crown,
                                semanticLabel: SkinSelectTextsConfig.vip,
                                variant: ThemeButtonVariant.primary,
                                onPressed: _openVip,
                              ),
                            ],
                            ThemeIconButtonWidget(
                              icon: ThemeIconsConfig.users,
                              semanticLabel: SkinSelectTextsConfig.list,
                              variant: ThemeButtonVariant.neutral,
                              onPressed: _openList,
                            ),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ThemeSizesConfig.spaceSm,
                          children: [
                            SizedBox(
                              width: SkinSelectConfig.enterWidth,
                              child: ThemeButtonWidget(
                                label: SkinSelectTextsConfig.enter,
                                variant: ThemeButtonVariant.primary,
                                enabled: !_busy,
                                busy: _busy,
                                onPressed: _enter,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: ThemeIconButtonWidget(
                          icon: ThemeIconsConfig.logOut,
                          semanticLabel: SkinSelectTextsConfig.back,
                          variant: ThemeButtonVariant.neutral,
                          onPressed: _signOut,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isListOpen) ...[
                Positioned.fill(
                  child: SkinSelectListWidget(
                    skins: _skins,
                    selectedSkin: _selectedSkin,
                    lockedSkins: _lockedSkins(),
                    onChoose: _choose,
                    onClose: _closeList,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
