import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_feedback_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glossy_widget.dart';

class WorldControlButtonWidget extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final bool active;
  final bool pressed;
  final double size;
  final double iconSize;
  final VoidCallback onPressStart;
  final VoidCallback onPressEnd;

  const WorldControlButtonWidget({
    required this.icon,
    required this.semanticLabel,
    required this.active,
    required this.pressed,
    required this.size,
    required this.iconSize,
    required this.onPressStart,
    required this.onPressEnd,
    super.key,
  });

  void _down(PointerDownEvent event) {
    ThemeFeedbackConfig.onTap();
    onPressStart();
  }

  void _up(PointerUpEvent event) {
    onPressEnd();
  }

  void _cancel(PointerCancelEvent event) {
    onPressEnd();
  }

  void _tap() {
    ThemeFeedbackConfig.onTap();
    onPressStart();
    onPressEnd();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        button: true,
        toggled: active,
        label: semanticLabel,
        excludeSemantics: true,
        onTap: _tap,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerUp: _up,
          onPointerCancel: _cancel,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: AnimatedScale(
              scale: pressed ? ThemeSizesConfig.pressedScale : 1,
              duration: ThemeSizesConfig.motionPress,
              curve: Curves.easeOut,
              child: ThemeGlossyWidget(
                color: active ? ThemeColorsConfig.secondary : ThemeColorsConfig.surface,
                radius: size,
                depth: ThemeSizesConfig.buttonDepth,
                pressed: pressed,
                hovered: false,
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: active ? ThemeColorsConfig.onSecondary : ThemeColorsConfig.ink,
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
