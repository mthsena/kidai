import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glossy_widget.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';

class WorldActionButtonWidget extends StatelessWidget {
  final bool running;
  final bool pressed;
  final VoidCallback onHold;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRelease;

  const WorldActionButtonWidget({
    required this.running,
    required this.pressed,
    required this.onHold,
    required this.onTap,
    required this.onLongPress,
    required this.onRelease,
    super.key,
  });

  void _down(TapDownDetails details) {
    onHold();
  }

  void _longPressStart(LongPressStartDetails details) {
    HapticFeedback.mediumImpact();
    onLongPress();
  }

  void _longPressEnd(LongPressEndDetails details) {
    onRelease();
  }

  @override
  Widget build(BuildContext context) {
    final String hint = running ? WorldTextsConfig.actionHintRunning : WorldTextsConfig.actionHintWalking;
    return Tooltip(
      message: hint,
      child: Semantics(
        button: true,
        toggled: running,
        label: WorldTextsConfig.actionButton,
        hint: hint,
        excludeSemantics: true,
        onTap: onTap,
        onLongPress: onLongPress,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _down,
          onTap: onTap,
          onTapCancel: onRelease,
          onLongPressStart: _longPressStart,
          onLongPressEnd: _longPressEnd,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: SizedBox.square(
              dimension: WorldHudConfig.joystickSize,
              child: Center(
                child: AnimatedScale(
                  scale: pressed ? ThemeSizesConfig.pressedScale : 1,
                  duration: ThemeSizesConfig.motionPress,
                  curve: Curves.easeOut,
                  child: SizedBox.square(
                    dimension: WorldHudConfig.buttonSize,
                    child: ThemeGlossyWidget(
                      color: ThemeColorsConfig.secondary,
                      radius: WorldHudConfig.buttonSize,
                      depth: ThemeSizesConfig.buttonDepth,
                      pressed: pressed,
                      hovered: false,
                      child: const Center(
                        child: Icon(
                          ThemeIconsConfig.arrowUp,
                          size: WorldHudConfig.buttonIconSize,
                          color: ThemeColorsConfig.onSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
