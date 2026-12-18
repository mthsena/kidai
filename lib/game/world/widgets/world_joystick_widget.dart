import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glossy_widget.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_stick_model.dart';

class WorldJoystickWidget extends StatelessWidget {
  static const double _radius = (WorldHudConfig.joystickSize - WorldHudConfig.buttonSize) / 2;
  final WorldStickModel stick;
  final void Function(double x, double y) onChanged;

  const WorldJoystickWidget({
    required this.stick,
    required this.onChanged,
    super.key,
  });

  void _move(Offset localPosition) {
    const Offset center = Offset(WorldHudConfig.joystickSize / 2, WorldHudConfig.joystickSize / 2);
    final Offset offset = localPosition - center;
    final double distance = offset.distance;
    final Offset clamped = distance > _radius ? offset * (_radius / distance) : offset;
    onChanged(clamped.dx / _radius, -clamped.dy / _radius);
  }

  void _start(DragStartDetails details) {
    _move(details.localPosition);
  }

  void _update(DragUpdateDetails details) {
    _move(details.localPosition);
  }

  void _end(DragEndDetails details) {
    _release();
  }

  void _release() {
    onChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    final Offset knob = Offset(stick.x, -stick.y);
    final Offset limited = knob.distance > 1 ? knob / knob.distance : knob;
    final bool active = stick.x != 0 || stick.y != 0;
    return Semantics(
      label: WorldTextsConfig.joystick,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: _start,
        onPanUpdate: _update,
        onPanEnd: _end,
        onPanCancel: _release,
        child: SizedBox.square(
          dimension: WorldHudConfig.joystickSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<Offset>(
                tween: Tween<Offset>(end: limited * _radius),
                duration: stick.touching ? Duration.zero : ThemeSizesConfig.motionShort,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, Offset offset, Widget? child) {
                  return Transform.translate(offset: offset, child: child);
                },
                child: SizedBox.square(
                  dimension: WorldHudConfig.buttonSize,
                  child: ThemeGlossyWidget(
                    color: ThemeColorsConfig.secondary,
                    radius: WorldHudConfig.buttonSize,
                    depth: ThemeSizesConfig.buttonDepth,
                    pressed: active,
                    hovered: false,
                    child: const Center(
                      child: Icon(
                        ThemeIconsConfig.gamepadDirectional,
                        size: WorldHudConfig.buttonIconSize,
                        color: ThemeColorsConfig.onSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
