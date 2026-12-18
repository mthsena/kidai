import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glossy_widget.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';

class WorldJoystickWidget extends StatefulWidget {
  final void Function(double x, double y) onChanged;

  const WorldJoystickWidget({
    required this.onChanged,
    super.key,
  });

  @override
  State<WorldJoystickWidget> createState() {
    return _WorldJoystickWidgetState();
  }
}

class _WorldJoystickWidgetState extends State<WorldJoystickWidget> {
  static const double _radius = (WorldHudConfig.joystickSize - WorldHudConfig.joystickKnobSize) / 2;
  Offset _knob = Offset.zero;

  void _move(Offset localPosition) {
    const Offset center = Offset(WorldHudConfig.joystickSize / 2, WorldHudConfig.joystickSize / 2);
    final Offset offset = localPosition - center;
    final double distance = offset.distance;
    final Offset clamped = distance > _radius ? offset * (_radius / distance) : offset;
    setState(() {
      _knob = clamped;
    });
    widget.onChanged(clamped.dx / _radius, -clamped.dy / _radius);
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
    setState(() {
      _knob = Offset.zero;
    });
    widget.onChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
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
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ThemeColorsConfig.glass,
                  border: Border.all(color: ThemeColorsConfig.glassBorder, width: ThemeSizesConfig.borderWidth),
                  boxShadow: const [
                    BoxShadow(
                      color: ThemeColorsConfig.shadow,
                      blurRadius: ThemeSizesConfig.shadowBlur,
                      offset: Offset(0, ThemeSizesConfig.shadowOffset),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: _knob,
                child: const SizedBox.square(
                  dimension: WorldHudConfig.joystickKnobSize,
                  child: ThemeGlossyWidget(
                    color: ThemeColorsConfig.secondary,
                    radius: WorldHudConfig.joystickKnobSize,
                    depth: ThemeSizesConfig.buttonDepth,
                    child: SizedBox.expand(),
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
