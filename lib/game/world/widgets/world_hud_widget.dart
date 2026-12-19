import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/settings/models/settings_hud_anchor_model.dart';
import '../../../core/settings/models/settings_hud_axis_model.dart';
import '../../../core/settings/models/settings_hud_side_model.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../features/settings/configs/settings_texts_config.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_skin_model.dart';
import '../../mood/configs/mood_config.dart';
import '../../mood/configs/mood_texts_config.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_level_model.dart';
import '../models/world_minimap_model.dart';
import '../models/world_prop_model.dart';
import '../models/world_status_model.dart';
import '../models/world_stick_model.dart';
import 'world_action_button_widget.dart';
import 'world_clock_widget.dart';
import 'world_control_button_widget.dart';
import 'world_fps_widget.dart';
import 'world_hud_menus_widget.dart';
import 'world_joystick_widget.dart';
import 'world_minimap_widget.dart';
import 'world_player_card_widget.dart';
import 'world_status_widget.dart';

class WorldHudWidget extends StatelessWidget {
  final CharacterSkin skin;
  final String nickname;
  final List<String> moods;
  final bool isMoodPressed;
  final ValueListenable<WorldMinimapModel> minimap;
  final List<WorldPropModel> minimapProps;
  final bool isRunning;
  final List<WorldStatus> statuses;
  final bool isActionPressed;
  final Set<CharacterAnimation> pressedActions;
  final ValueListenable<WorldStickModel> stick;
  final SettingsModel settings;
  final ValueListenable<int> fps;
  final VoidCallback onActionHold;
  final VoidCallback onActionTap;
  final VoidCallback onActionLongPress;
  final VoidCallback onActionRelease;
  final VoidCallback onOpenSettings;
  final bool isEmoteMenuOpen;
  final bool isSystemMenuOpen;
  final VoidCallback onToggleSystemMenu;
  final VoidCallback onToggleEmotes;
  final VoidCallback onOpenMood;
  final void Function(double x, double y) onStickChanged;
  final void Function(CharacterAnimation action) onActionPressStart;
  final void Function(CharacterAnimation action) onActionPressEnd;
  final VoidCallback onExitToSelection;

  const WorldHudWidget({
    required this.skin,
    required this.nickname,
    required this.moods,
    required this.isMoodPressed,
    required this.minimap,
    required this.minimapProps,
    required this.isRunning,
    required this.statuses,
    required this.isActionPressed,
    required this.pressedActions,
    required this.stick,
    required this.settings,
    required this.fps,
    required this.onActionHold,
    required this.onActionTap,
    required this.onActionLongPress,
    required this.onActionRelease,
    required this.onOpenSettings,
    required this.isEmoteMenuOpen,
    required this.isSystemMenuOpen,
    required this.onToggleSystemMenu,
    required this.onToggleEmotes,
    required this.onOpenMood,
    required this.onStickChanged,
    required this.onActionPressStart,
    required this.onActionPressEnd,
    required this.onExitToSelection,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool cardLeft = settings.cardSide == SettingsHudSide.left;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Stack(
          children: [
            Align(
              alignment: cardLeft ? Alignment.topLeft : Alignment.topRight,
              child: _column(
                alignRight: !cardLeft,
                children: [
                  Opacity(
                    opacity: settings.hudOpacity,
                    child: WorldPlayerCardWidget(
                      skin: skin,
                      nickname: nickname,
                      level: WorldLevel.beginner,
                      experience: 0,
                      progress: 0,
                    ),
                  ),
                  ..._extras(anchor: SettingsHudAnchor.card, alignRight: !cardLeft),
                ],
              ),
            ),
            Align(
              alignment: cardLeft ? Alignment.topRight : Alignment.topLeft,
              child: _column(
                alignRight: cardLeft,
                children: [
                  Opacity(
                    opacity: settings.hudOpacity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: ThemeSizesConfig.spaceXs,
                      children: [
                        if (settings.showMinimap) ...[
                          ValueListenableBuilder<WorldMinimapModel>(
                            valueListenable: minimap,
                            builder: (BuildContext context, WorldMinimapModel value, Widget? child) {
                              return WorldMinimapWidget(
                                props: minimapProps,
                                player: value,
                                size: WorldHudConfig.minimapSize * settings.minimapScale,
                              );
                            },
                          ),
                        ],
                        if (settings.showClock) ...[
                          const WorldClockWidget(),
                        ],
                        if (settings.showFps) ...[
                          ValueListenableBuilder<int>(
                            valueListenable: fps,
                            builder: (BuildContext context, int value, Widget? child) {
                              return WorldFpsWidget(label: SettingsTextsConfig.fpsCounter(value));
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  ..._extras(anchor: SettingsHudAnchor.minimap, alignRight: cardLeft),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Opacity(
                opacity: settings.controlsOpacity,
                child: ValueListenableBuilder<WorldStickModel>(
                  valueListenable: stick,
                  builder: (BuildContext context, WorldStickModel value, Widget? child) {
                    return WorldJoystickWidget(stick: value, onChanged: onStickChanged);
                  },
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Opacity(
                opacity: settings.controlsOpacity,
                child: WorldActionButtonWidget(
                  running: isRunning,
                  pressed: isActionPressed || pressedActions.contains(CharacterAnimation.jump),
                  onHold: onActionHold,
                  onTap: onActionTap,
                  onLongPress: onActionLongPress,
                  onRelease: onActionRelease,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _column({
    required bool alignRight,
    required List<Widget> children,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      spacing: ThemeSizesConfig.spaceMd,
      children: children,
    );
  }

  List<Widget> _extras({
    required SettingsHudAnchor anchor,
    required bool alignRight,
  }) {
    return [
      if (settings.statusAnchor == anchor && statuses.isNotEmpty) ...[
        Opacity(
          opacity: settings.hudOpacity,
          child: _statuses(alignRight: alignRight),
        ),
      ],
      if (settings.menusAnchor == anchor) ...[
        Opacity(
          opacity: settings.controlsOpacity,
          child: WorldHudMenusWidget(
            menuToggle: WorldControlButtonWidget(
              icon: isSystemMenuOpen ? ThemeIconsConfig.x : ThemeIconsConfig.menu,
              semanticLabel: isSystemMenuOpen ? WorldTextsConfig.closeMenu : WorldTextsConfig.menu,
              active: isSystemMenuOpen,
              pressed: false,
              size: WorldHudConfig.buttonSize,
              iconSize: WorldHudConfig.buttonIconSize,
              onPressStart: onToggleSystemMenu,
              onPressEnd: _noop,
            ),
            menuOptions: [
              if (isSystemMenuOpen) ...[
                _menuButton(
                  icon: ThemeIconsConfig.users,
                  semanticLabel: WorldTextsConfig.backToSelection,
                  active: false,
                  onPressed: onExitToSelection,
                ),
                _menuButton(
                  icon: ThemeIconsConfig.settings,
                  semanticLabel: SettingsTextsConfig.open,
                  active: false,
                  onPressed: onOpenSettings,
                ),
              ],
            ],
            emoteToggle: WorldControlButtonWidget(
              icon: isEmoteMenuOpen ? ThemeIconsConfig.x : ThemeIconsConfig.smile,
              semanticLabel: isEmoteMenuOpen ? WorldTextsConfig.closeEmotes : WorldTextsConfig.emotes,
              active: isEmoteMenuOpen,
              pressed: !isEmoteMenuOpen && (isMoodPressed || pressedActions.any(_isEmote)),
              size: WorldHudConfig.buttonSize,
              iconSize: WorldHudConfig.buttonIconSize,
              onPressStart: onToggleEmotes,
              onPressEnd: _noop,
            ),
            emoteOptions: [
              if (isEmoteMenuOpen) ...[
                WorldControlButtonWidget(
                  icon: ThemeIconsConfig.smilePlus,
                  semanticLabel: '${MoodTextsConfig.open} (1)',
                  active: moods.isNotEmpty,
                  pressed: isMoodPressed,
                  size: WorldHudConfig.buttonSize,
                  iconSize: WorldHudConfig.buttonIconSize,
                  onPressStart: onOpenMood,
                  onPressEnd: _noop,
                ),
                for (int index = 0; index < CharacterAnimation.emotes.length; index++) _emoteButton(index: index),
              ],
            ],
            axis: settings.menusAxis,
            alignRight: alignRight,
          ),
        ),
      ],
    ];
  }

  Widget _statuses({
    required bool alignRight,
  }) {
    final List<Widget> items = [
      for (final WorldStatus status in statuses) ..._status(status: status),
    ];
    if (settings.statusAxis == SettingsHudAxis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        spacing: ThemeSizesConfig.spaceSm,
        children: items,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ThemeSizesConfig.spaceSm,
      children: alignRight ? items.reversed.toList() : items,
    );
  }

  void _noop() {}

  bool _isEmote(CharacterAnimation action) {
    return action.isGesture;
  }

  Widget _menuButton({
    required IconData icon,
    required String semanticLabel,
    required bool active,
    required VoidCallback onPressed,
  }) {
    return WorldControlButtonWidget(
      icon: icon,
      semanticLabel: semanticLabel,
      active: active,
      pressed: false,
      size: WorldHudConfig.buttonSize,
      iconSize: WorldHudConfig.buttonIconSize,
      onPressStart: onPressed,
      onPressEnd: _noop,
    );
  }

  Widget _emoteButton({
    required int index,
  }) {
    final CharacterAnimation emote = CharacterAnimation.emotes[index];
    return WorldControlButtonWidget(
      icon: _iconOf(action: emote),
      semanticLabel: '${emote.label} (${index + 2})',
      active: false,
      pressed: pressedActions.contains(emote),
      size: WorldHudConfig.buttonSize,
      iconSize: WorldHudConfig.buttonIconSize,
      onPressStart: () {
        onActionPressStart(emote);
      },
      onPressEnd: () {
        onActionPressEnd(emote);
      },
    );
  }

  IconData _iconOf({
    required CharacterAnimation action,
  }) {
    switch (action) {
      case CharacterAnimation.wave:
        return ThemeIconsConfig.hand;
      case CharacterAnimation.dance:
        return ThemeIconsConfig.music;
      case CharacterAnimation.yes:
        return ThemeIconsConfig.thumbsUp;
      case CharacterAnimation.no:
        return ThemeIconsConfig.thumbsDown;
      case CharacterAnimation.jump:
        return ThemeIconsConfig.arrowUp;
      case CharacterAnimation.idle:
      case CharacterAnimation.walk:
      case CharacterAnimation.run:
        return ThemeIconsConfig.circle;
    }
  }

  List<Widget> _status({
    required WorldStatus status,
  }) {
    switch (status) {
      case WorldStatus.running:
        return const [
          WorldStatusWidget(
            key: ValueKey<WorldStatus>(WorldStatus.running),
            semanticLabel: WorldTextsConfig.runningStatus,
            child: Icon(ThemeIconsConfig.personRunning),
          ),
        ];
      case WorldStatus.mood:
        return [
          for (final String mood in moods)
            WorldStatusWidget(
              key: ValueKey<String>(mood),
              semanticLabel: '${MoodTextsConfig.current}: $mood',
              child: Text(mood, style: const TextStyle(fontSize: MoodConfig.statusEmojiSize)),
            ),
        ];
    }
  }
}
