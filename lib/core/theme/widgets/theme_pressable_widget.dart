import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_feedback_config.dart';
import '../configs/theme_sizes_config.dart';
import '../models/theme_press_state_model.dart';

class ThemePressableWidget extends StatefulWidget {
  final bool enabled;
  final double radius;
  final VoidCallback onPressed;
  final Widget Function(BuildContext context, ThemePressStateModel state) builder;

  const ThemePressableWidget({
    required this.enabled,
    required this.radius,
    required this.onPressed,
    required this.builder,
    super.key,
  });

  @override
  State<ThemePressableWidget> createState() {
    return _ThemePressableWidgetState();
  }
}

class _ThemePressableWidgetState extends State<ThemePressableWidget> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  void _setHovered(bool value) {
    setState(() {
      _hovered = value;
    });
  }

  void _setFocused(bool value) {
    setState(() {
      _focused = value;
    });
  }

  void _down(TapDownDetails details) {
    _setPressed(true);
  }

  void _up(TapUpDetails details) {
    _setPressed(false);
    ThemeFeedbackConfig.onTap();
    widget.onPressed();
  }

  void _cancel() {
    _setPressed(false);
  }

  Object? _activate(ActivateIntent intent) {
    ThemeFeedbackConfig.onTap();
    widget.onPressed();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool pressed = widget.enabled && _pressed;
    final bool hovered = widget.enabled && _hovered;
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    return FocusableActionDetector(
      enabled: widget.enabled,
      mouseCursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onShowHoverHighlight: _setHovered,
      onShowFocusHighlight: _setFocused,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled ? _down : null,
        onTapUp: widget.enabled ? _up : null,
        onTapCancel: widget.enabled ? _cancel : null,
        child: AnimatedScale(
          scale: pressed && !reducedMotion ? ThemeSizesConfig.pressedScale : 1,
          duration: ThemeSizesConfig.motionPress,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: ThemeSizesConfig.motionShort,
            curve: Curves.easeOutCubic,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(widget.radius)),
              border: Border.all(
                color: _focused && widget.enabled ? ThemeColorsConfig.secondary : ThemeColorsConfig.highlightClear,
                width: ThemeSizesConfig.focusRing,
              ),
            ),
            child: widget.builder(context, ThemePressStateModel(pressed: pressed, hovered: hovered)),
          ),
        ),
      ),
    );
  }
}
