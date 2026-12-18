import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../character/configs/character_texts_config.dart';
import '../../character/models/character_animation_model.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';
import 'world_control_button_widget.dart';
import 'world_joystick_widget.dart';

class WorldHudWidget extends StatelessWidget {
  final bool isRunning;
  final bool isTransparent;
  final bool showDevelopmentButtons;
  final VoidCallback onToggleRun;
  final VoidCallback onToggleTransparent;
  final bool isEmoteMenuOpen;
  final VoidCallback onToggleEmotes;
  final bool isTouring;
  final bool isPerformanceVisible;
  final VoidCallback onToggleTour;
  final VoidCallback onTogglePerformance;
  final void Function(double x, double y) onStickChanged;
  final void Function(CharacterAnimation action) onAction;
  final VoidCallback onOpenStyleGuide;
  final VoidCallback onOpenCharacterPreview;

  const WorldHudWidget({
    required this.isRunning,
    required this.isTransparent,
    required this.showDevelopmentButtons,
    required this.onToggleRun,
    required this.onToggleTransparent,
    required this.isEmoteMenuOpen,
    required this.onToggleEmotes,
    required this.isTouring,
    required this.isPerformanceVisible,
    required this.onToggleTour,
    required this.onTogglePerformance,
    required this.onStickChanged,
    required this.onAction,
    required this.onOpenStyleGuide,
    required this.onOpenCharacterPreview,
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
              alignment: Alignment.topRight,
              child: Wrap(
                spacing: ThemeSizesConfig.spaceMd,
                children: [
                  if (showDevelopmentButtons) ...[
                    ThemeIconButtonWidget(
                      icon: isTouring ? Icons.stop_rounded : Icons.route_rounded,
                      semanticLabel: isTouring ? WorldTextsConfig.stopTour : WorldTextsConfig.startTour,
                      variant: isTouring ? ThemeButtonVariant.primary : ThemeButtonVariant.neutral,
                      onPressed: onToggleTour,
                    ),
                    ThemeIconButtonWidget(
                      icon: Icons.speed_rounded,
                      semanticLabel: isPerformanceVisible
                          ? WorldTextsConfig.hidePerformance
                          : WorldTextsConfig.showPerformance,
                      variant: isPerformanceVisible ? ThemeButtonVariant.primary : ThemeButtonVariant.neutral,
                      onPressed: onTogglePerformance,
                    ),
                    ThemeIconButtonWidget(
                      icon: Icons.accessibility_new_rounded,
                      semanticLabel: CharacterTextsConfig.openPreview,
                      variant: ThemeButtonVariant.neutral,
                      onPressed: onOpenCharacterPreview,
                    ),
                    ThemeIconButtonWidget(
                      icon: Icons.palette_rounded,
                      semanticLabel: WorldTextsConfig.openStyleGuide,
                      variant: ThemeButtonVariant.neutral,
                      onPressed: onOpenStyleGuide,
                    ),
                  ],
                  ThemeIconButtonWidget(
                    icon: isTransparent ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    semanticLabel: isTransparent
                        ? WorldTextsConfig.makeControlsVisible
                        : WorldTextsConfig.makeControlsTransparent,
                    variant: ThemeButtonVariant.neutral,
                    onPressed: onToggleTransparent,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Opacity(
                opacity: opacity,
                child: WorldJoystickWidget(onChanged: onStickChanged),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Opacity(
                opacity: opacity,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: ThemeSizesConfig.spaceMd,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: ThemeSizesConfig.spaceMd,
                      children: [
                        if (isEmoteMenuOpen) ...[
                          for (int index = CharacterAnimation.emotes.length - 1; index >= 0; index--)
                            _emoteButton(index: index),
                        ],
                        WorldControlButtonWidget(
                          icon: isEmoteMenuOpen ? Icons.close_rounded : Icons.emoji_emotions_rounded,
                          semanticLabel: isEmoteMenuOpen ? WorldTextsConfig.closeEmotes : WorldTextsConfig.emotes,
                          active: isEmoteMenuOpen,
                          size: WorldHudConfig.actionSize,
                          iconSize: WorldHudConfig.actionIconSize,
                          onPressed: onToggleEmotes,
                        ),
                      ],
                    ),
                    WorldControlButtonWidget(
                      icon: Icons.directions_run_rounded,
                      semanticLabel: isRunning ? WorldTextsConfig.runOff : WorldTextsConfig.runOn,
                      active: isRunning,
                      size: WorldHudConfig.actionSize,
                      iconSize: WorldHudConfig.actionIconSize,
                      onPressed: onToggleRun,
                    ),
                    WorldControlButtonWidget(
                      icon: Icons.arrow_upward_rounded,
                      semanticLabel: WorldTextsConfig.jump,
                      active: true,
                      size: WorldHudConfig.jumpSize,
                      iconSize: WorldHudConfig.jumpIconSize,
                      onPressed: _jump,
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

  void _jump() {
    onAction(CharacterAnimation.jump);
  }

  Widget _emoteButton({
    required int index,
  }) {
    final CharacterAnimation emote = CharacterAnimation.emotes[index];
    return WorldControlButtonWidget(
      icon: _iconOf(action: emote),
      semanticLabel: '${emote.label} (${index + 1})',
      active: false,
      size: WorldHudConfig.actionSize,
      iconSize: WorldHudConfig.actionIconSize,
      onPressed: () {
        onAction(emote);
      },
    );
  }

  IconData _iconOf({
    required CharacterAnimation action,
  }) {
    switch (action) {
      case CharacterAnimation.jump:
        return Icons.arrow_upward_rounded;
      case CharacterAnimation.wave:
        return Icons.waving_hand_rounded;
      case CharacterAnimation.dance:
        return Icons.music_note_rounded;
      case CharacterAnimation.yes:
        return Icons.thumb_up_alt_rounded;
      case CharacterAnimation.no:
        return Icons.thumb_down_alt_rounded;
      case CharacterAnimation.idle:
      case CharacterAnimation.walk:
      case CharacterAnimation.run:
        return Icons.circle_outlined;
    }
  }
}
