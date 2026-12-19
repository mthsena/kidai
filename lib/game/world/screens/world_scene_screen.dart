import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

import '../../../core/audio/models/audio_ambience_model.dart';
import '../../../core/audio/models/audio_settings_model.dart';
import '../../../core/audio/models/audio_track_model.dart';
import '../../../core/audio/services/audio_service.dart';
import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/render/services/render_viewer_service.dart';
import '../../../core/settings/models/settings_fps_limit_model.dart';
import '../../../core/settings/models/settings_quality_model.dart';
import '../../../core/settings/models/settings_resolution_model.dart';
import '../../../core/settings/models/settings_shadow_model.dart';
import '../../../core/settings/services/settings_service.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/routes/theme_window_route.dart';
import '../../../features/settings/models/settings_actions_model.dart';
import '../../../features/settings/widgets/settings_panel_widget.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_skin_model.dart';
import '../../mood/services/mood_selection_service.dart';
import '../../mood/widgets/mood_picker_widget.dart';
import '../configs/world_crowd_config.dart';
import '../models/world_nameplate_model.dart';
import '../models/world_performance_model.dart';
import '../models/world_status_model.dart';
import '../services/world_exit_service.dart';
import '../services/world_input_service.dart';
import '../services/world_scene_service.dart';
import '../services/world_status_order_service.dart';
import '../widgets/world_exit_confirmation_widget.dart';
import '../widgets/world_exit_widget.dart';
import '../widgets/world_hud_widget.dart';
import '../widgets/world_nameplate_widget.dart';
import '../widgets/world_performance_panel_widget.dart';

class WorldSceneScreen extends StatefulWidget {
  final CharacterSkin skin;
  final String nickname;
  final List<String> moods;
  final int moodLimit;
  final int moodTone;
  final void Function(List<String> moods, int moodTone) onMoodChanged;
  final VoidCallback onReady;

  const WorldSceneScreen({
    required this.skin,
    required this.nickname,
    required this.moods,
    required this.moodLimit,
    required this.moodTone,
    required this.onMoodChanged,
    required this.onReady,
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
  bool _isEmoteMenuOpen = false;
  bool _isMoodOpen = false;
  bool _isSettingsOpen = false;
  final SettingsService _settingsService = injection.get<SettingsService>();
  late final SettingsActionsModel _settingsActions = SettingsActionsModel(
    onQuality: _chooseQuality,
    onResolution: _chooseResolution,
    onShadow: _chooseShadow,
    onFpsLimit: _chooseFpsLimit,
    onGlassBlur: _chooseGlassBlur,
    onValue: _changeSetting,
    onAudio: _changeAudio,
    onCrowd: _changeCrowd,
    onReset: _resetSettings,
    onClose: _closeSettings,
  );
  final AudioService _audioService = injection.get<AudioService>();
  final MoodSelectionService _moodSelection = MoodSelectionService();
  late List<String> _moods = _moodSelection.limited(moods: widget.moods, limit: widget.moodLimit);
  late int _moodTone = widget.moodTone;
  bool _isSystemMenuOpen = false;
  final WorldStatusOrderService _statusOrder = WorldStatusOrderService();
  List<WorldStatus> _statuses = [];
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
    _input.attachKeyboard();
    _input.moodPressed.addListener(_onMoodKey);
    _input.running.addListener(_onRunningChanged);
    _sceneService.progress.addListener(_onProgress);
    _syncStatuses();
  }

  void _syncStatuses() {
    _statuses = _statusOrder.sync(
      current: _statuses,
      active: {
        if (_input.running.value) WorldStatus.running,
        if (_moods.isNotEmpty) WorldStatus.mood,
      },
    );
  }

  void _onRunningChanged() {
    setState(_syncStatuses);
  }

  void _onProgress() {
    if (!_sceneService.progress.value.isComplete) {
      return;
    }
    _sceneService.progress.removeListener(_onProgress);
    _audioService.music(track: AudioTrack.map);
    _audioService.ambienceTo(ambience: AudioAmbience.forest);
    widget.onReady();
  }

  WorldInputService get _input {
    return _sceneService.inputService;
  }

  @override
  void dispose() {
    _input.moodPressed.removeListener(_onMoodKey);
    _input.running.removeListener(_onRunningChanged);
    _sceneService.progress.removeListener(_onProgress);
    _audioService.ambienceTo(ambience: AudioAmbience.none);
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

  void _actionHold() {
    _input.holdActionButton();
  }

  void _actionTap() {
    _input.tapActionButton();
  }

  void _actionLongPress() {
    _input.longPressActionButton();
    _logService.send('world_avatar_pace_changed running=${_input.running.value}');
  }

  void _actionRelease() {
    _input.releaseActionButton();
  }

  void _actionPressStart(CharacterAnimation action) {
    _input.pressAction(action: action);
    if (!action.isGesture || !_isEmoteMenuOpen) {
      return;
    }
    _input.releaseAction(action: action);
    setState(() {
      _isEmoteMenuOpen = false;
    });
  }

  void _actionPressEnd(CharacterAnimation action) {
    _input.releaseAction(action: action);
  }

  void _toggleSystemMenu() {
    setState(() {
      _isSystemMenuOpen = !_isSystemMenuOpen;
    });
  }

  void _closeSystemMenu() {
    _isSystemMenuOpen = false;
  }

  void _onMoodKey() {
    if (!_input.moodPressed.value) {
      return;
    }
    setState(() {
      _isMoodOpen = !_isMoodOpen;
      _isEmoteMenuOpen = false;
    });
  }

  void _openMood() {
    setState(() {
      _isMoodOpen = true;
      _isEmoteMenuOpen = false;
    });
  }

  void _closeMood() {
    setState(() {
      _isMoodOpen = false;
    });
  }

  void _selectMood(String mood, int tone) {
    _changeMoods(
      moods: _moodSelection.add(moods: _moods, mood: mood, limit: widget.moodLimit),
      tone: tone,
    );
  }

  void _changeMoods({
    required List<String> moods,
    required int tone,
  }) {
    setState(() {
      _moods = moods;
      _moodTone = tone;
      _isMoodOpen = false;
      _syncStatuses();
    });
    _logService.send('world_mood_changed moods=${moods.length} tone=$tone');
    widget.onMoodChanged(moods, tone);
  }

  void _clearMood() {
    _changeMoods(moods: const [], tone: _moodTone);
  }

  void _toggleEmotes() {
    setState(() {
      _isEmoteMenuOpen = !_isEmoteMenuOpen;
    });
  }

  Widget _buildHud(BuildContext context, Widget? child) {
    return WorldHudWidget(
      skin: widget.skin,
      nickname: widget.nickname,
      moods: _moods,
      isMoodPressed: _input.moodPressed.value,
      minimap: _sceneService.minimap,
      minimapProps: _sceneService.minimapProps,
      isRunning: _input.running.value,
      statuses: _statuses,
      isActionPressed: _input.actionHeld.value || _input.runPressed.value,
      pressedActions: _input.pressedActions.value,
      stick: _input.stick,
      settings: _settingsService.settings.value,
      fps: _sceneService.fps,
      onActionHold: _actionHold,
      onActionTap: _actionTap,
      onActionLongPress: _actionLongPress,
      onActionRelease: _actionRelease,
      onOpenSettings: _openSettings,
      isEmoteMenuOpen: _isEmoteMenuOpen,
      isSystemMenuOpen: _isSystemMenuOpen,
      onToggleSystemMenu: _toggleSystemMenu,
      onToggleEmotes: _toggleEmotes,
      onOpenMood: _openMood,
      onStickChanged: _changeStick,
      onActionPressStart: _actionPressStart,
      onActionPressEnd: _actionPressEnd,
      onExitToSelection: _exitToSelection,
    );
  }

  Widget _buildNameplate(BuildContext context, WorldNameplateModel nameplate, Widget? child) {
    return WorldNameplateWidget(nickname: widget.nickname, moods: _moods, nameplate: nameplate);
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

  void _openSettings() {
    setState(() {
      _closeSystemMenu();
      _isSettingsOpen = true;
    });
    _logService.send('world_settings_opened');
  }

  void _closeSettings() {
    setState(() {
      _isSettingsOpen = false;
    });
  }

  void _chooseQuality(SettingsQuality quality) {
    _settingsService.chooseQuality(quality: quality);
    _logService.send('settings_quality_changed quality=${quality.name}');
  }

  void _chooseResolution(SettingsResolution resolution) {
    _settingsService.setResolution(resolution: resolution);
  }

  void _chooseShadow(SettingsShadow shadow) {
    _settingsService.setShadow(shadow: shadow);
  }

  void _chooseFpsLimit(SettingsFpsLimit limit) {
    _settingsService.setFpsLimit(limit: limit);
  }

  void _chooseGlassBlur(bool enabled) {
    _settingsService.setGlassBlur(enabled: enabled);
  }

  void _changeSetting(String key, Object value) {
    _settingsService.setValue(key: key, value: value);
  }

  void _changeAudio(AudioSettingsModel next) {
    _audioService.change(next: next);
  }

  void _changeCrowd(int count) {
    _sceneService.setCrowd(target: count);
  }

  void _resetSettings() {
    _settingsService.reset();
    _audioService.change(next: AudioSettingsModel.defaults);
  }

  Widget _buildSettings(BuildContext context, Widget? child) {
    return SettingsPanelWidget(
      settings: _settingsService.settings.value,
      audio: _audioService.settings.value,
      crowd: _sceneService.crowdCount.value,
      crowdOptions: WorldCrowdConfig.counts,
      showTest: EnvConfig.appEnv == EnvMode.stag,
      actions: _settingsActions,
    );
  }

  void _changeStick(double x, double y) {
    _input.setTouchStick(x: x, y: y);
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
    if (_isSystemMenuOpen) {
      setState(_closeSystemMenu);
    }
    if (_exitService.remaining.value > 0 || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final bool? confirmed = await Navigator.of(
      context,
    ).push<bool>(ThemeWindowRoute<bool>(window: const WorldExitConfirmationWidget()));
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
          ListenableBuilder(
            listenable: Listenable.merge([
              _input.running,
              _input.runPressed,
              _input.actionHeld,
              _input.moodPressed,
              _input.pressedActions,
              _sceneService.crowdCount,
              _settingsService.settings,
            ]),
            builder: _buildHud,
          ),
          if (_isMoodOpen) ...[
            Positioned.fill(
              child: MoodPickerWidget(
                moods: _moods,
                tone: _moodTone,
                onSelect: _selectMood,
                onClear: _clearMood,
                onClose: _closeMood,
              ),
            ),
          ],
          if (_isSettingsOpen) ...[
            Positioned.fill(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _settingsService.settings,
                  _audioService.settings,
                  _sceneService.crowdCount,
                ]),
                builder: _buildSettings,
              ),
            ),
          ],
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
        ],
      ),
    );
  }
}
