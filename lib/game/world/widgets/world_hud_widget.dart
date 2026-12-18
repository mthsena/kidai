import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_skin_model.dart';
import '../../mood/configs/mood_config.dart';
import '../../mood/configs/mood_texts_config.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_buff_model.dart';
import '../models/world_level_model.dart';
import '../models/world_minimap_model.dart';
import '../models/world_prop_model.dart';
import '../models/world_stick_model.dart';
import 'world_action_button_widget.dart';
import 'world_buff_widget.dart';
import 'world_clock_widget.dart';
import 'world_control_button_widget.dart';
import 'world_joystick_widget.dart';
import 'world_minimap_widget.dart';
import 'world_player_card_widget.dart';

class WorldHudWidget extends StatelessWidget {
  final CharacterSkin skin;
  final String nickname;
  final List<String> moods;
  final bool isMoodPressed;
  final ValueListenable<WorldMinimapModel> minimap;
  final List<WorldPropModel> minimapProps;
  final bool isRunning;
  final List<WorldBuff> buffs;
  final bool isActionPressed;
  final Set<CharacterAnimation> pressedActions;
  final ValueListenable<WorldStickModel> stick;
  final bool isTransparent;
  final bool showDevelopmentButtons;
  final VoidCallback onActionHold;
  final VoidCallback onActionTap;
  final VoidCallback onActionLongPress;
  final VoidCallback onActionRelease;
  final VoidCallback onToggleTransparent;
  final VoidCallback onOpenSound;
  final bool isEmoteMenuOpen;
  final bool isSystemMenuOpen;
  final VoidCallback onToggleSystemMenu;
  final VoidCallback onToggleEmotes;
  final VoidCallback onOpenMood;
  final bool isPerformanceVisible;
  final VoidCallback onTogglePerformance;
  final bool isCrowdActive;
  final VoidCallback onToggleCrowd;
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
    required this.buffs,
    required this.isActionPressed,
    required this.pressedActions,
    required this.stick,
    required this.isTransparent,
    required this.showDevelopmentButtons,
    required this.onActionHold,
    required this.onActionTap,
    required this.onActionLongPress,
    required this.onActionRelease,
    required this.onToggleTransparent,
    required this.onOpenSound,
    required this.isEmoteMenuOpen,
    required this.isSystemMenuOpen,
    required this.onToggleSystemMenu,
    required this.onToggleEmotes,
    required this.onOpenMood,
    required this.isPerformanceVisible,
    required this.onTogglePerformance,
    required this.isCrowdActive,
    required this.onToggleCrowd,
    required this.onStickChanged,
    required this.onActionPressStart,
    required this.onActionPressEnd,
    required this.onExitToSelection,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double opacity = isTransparent ? WorldHudConfig.transparentOpacity : 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ThemeSizesConfig.spaceSm,
                children: [
                  WorldPlayerCardWidget(
                    skin: skin,
                    nickname: nickname,
                    level: WorldLevel.beginner,
                    experience: 0,
                    progress: 0,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ThemeSizesConfig.spaceSm,
                    children: [
                      for (final WorldBuff buff in buffs) ..._buff(buff: buff),
                    ],
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: ThemeSizesConfig.spaceMd,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ThemeSizesConfig.spaceXs,
                    children: [
                      ValueListenableBuilder<WorldMinimapModel>(
                        valueListenable: minimap,
                        builder: (BuildContext context, WorldMinimapModel value, Widget? child) {
                          return WorldMinimapWidget(
                            props: minimapProps,
                            player: value,
                            size: WorldHudConfig.minimapSize,
                          );
                        },
                      ),
                      const WorldClockWidget(),
                    ],
                  ),
                  Opacity(
                    opacity: opacity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: ThemeSizesConfig.spaceMd,
                      children: [
                        _row(
                          options: [
                            if (isSystemMenuOpen) ...[
                              _menuButton(
                                icon: ThemeIconsConfig.users,
                                semanticLabel: WorldTextsConfig.backToSelection,
                                active: false,
                                onPressed: onExitToSelection,
                              ),
                              _menuButton(
                                icon: isTransparent ? ThemeIconsConfig.eye : ThemeIconsConfig.eyeOff,
                                semanticLabel: isTransparent
                                    ? WorldTextsConfig.makeControlsVisible
                                    : WorldTextsConfig.makeControlsTransparent,
                                active: isTransparent,
                                onPressed: onToggleTransparent,
                              ),
                              _menuButton(
                                icon: ThemeIconsConfig.volume2,
                                semanticLabel: WorldTextsConfig.sound,
                                active: false,
                                onPressed: onOpenSound,
                              ),
                              if (showDevelopmentButtons) ...[
                                _menuButton(
                                  icon: ThemeIconsConfig.gauge,
                                  semanticLabel: isPerformanceVisible
                                      ? WorldTextsConfig.hidePerformance
                                      : WorldTextsConfig.showPerformance,
                                  active: isPerformanceVisible,
                                  onPressed: onTogglePerformance,
                                ),
                                _menuButton(
                                  icon: ThemeIconsConfig.userPlus,
                                  semanticLabel: WorldTextsConfig.crowdButton,
                                  active: isCrowdActive,
                                  onPressed: onToggleCrowd,
                                ),
                              ],
                            ],
                          ],
                          toggle: WorldControlButtonWidget(
                            icon: isSystemMenuOpen ? ThemeIconsConfig.x : ThemeIconsConfig.menu,
                            semanticLabel: isSystemMenuOpen ? WorldTextsConfig.closeMenu : WorldTextsConfig.menu,
                            active: isSystemMenuOpen,
                            pressed: false,
                            size: WorldHudConfig.buttonSize,
                            iconSize: WorldHudConfig.buttonIconSize,
                            onPressStart: onToggleSystemMenu,
                            onPressEnd: _noop,
                          ),
                        ),
                        _row(
                          options: [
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
                              for (int index = 0; index < CharacterAnimation.emotes.length; index++)
                                _emoteButton(index: index),
                            ],
                          ],
                          toggle: WorldControlButtonWidget(
                            icon: isEmoteMenuOpen ? ThemeIconsConfig.x : ThemeIconsConfig.smile,
                            semanticLabel: isEmoteMenuOpen ? WorldTextsConfig.closeEmotes : WorldTextsConfig.emotes,
                            active: isEmoteMenuOpen,
                            pressed: !isEmoteMenuOpen && (isMoodPressed || pressedActions.any(_isEmote)),
                            size: WorldHudConfig.buttonSize,
                            iconSize: WorldHudConfig.buttonIconSize,
                            onPressStart: onToggleEmotes,
                            onPressEnd: _noop,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Opacity(
                opacity: opacity,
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
                opacity: opacity,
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

  Widget _row({
    required List<Widget> options,
    required Widget toggle,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ThemeSizesConfig.spaceMd,
      children: [
        ...options.reversed,
        toggle,
      ],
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

  List<Widget> _buff({
    required WorldBuff buff,
  }) {
    switch (buff) {
      case WorldBuff.running:
        return const [
          WorldBuffWidget(
            key: ValueKey<WorldBuff>(WorldBuff.running),
            semanticLabel: WorldTextsConfig.runningBuff,
            child: Icon(ThemeIconsConfig.personRunning),
          ),
        ];
      case WorldBuff.mood:
        return [
          for (final String mood in moods)
            WorldBuffWidget(
              key: ValueKey<String>(mood),
              semanticLabel: '${MoodTextsConfig.current}: $mood',
              child: Text(mood, style: const TextStyle(fontSize: MoodConfig.buffEmojiSize)),
            ),
        ];
    }
  }
}
