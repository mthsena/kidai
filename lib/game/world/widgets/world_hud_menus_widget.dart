import 'package:material_ui/material_ui.dart';

import '../../../core/settings/models/settings_hud_axis_model.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';

class WorldHudMenusWidget extends StatelessWidget {
  final Widget menuToggle;
  final List<Widget> menuOptions;
  final Widget emoteToggle;
  final List<Widget> emoteOptions;
  final SettingsHudAxis axis;
  final bool alignRight;

  const WorldHudMenusWidget({
    required this.menuToggle,
    required this.menuOptions,
    required this.emoteToggle,
    required this.emoteOptions,
    required this.axis,
    required this.alignRight,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (axis == SettingsHudAxis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        spacing: ThemeSizesConfig.spaceMd,
        children: [
          _line(toggle: menuToggle, options: menuOptions),
          _line(toggle: emoteToggle, options: emoteOptions),
        ],
      );
    }
    final List<Widget> stacks = [
      _stack(toggle: menuToggle, options: menuOptions),
      _stack(toggle: emoteToggle, options: emoteOptions),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ThemeSizesConfig.spaceMd,
      children: alignRight ? stacks.reversed.toList() : stacks,
    );
  }

  Widget _line({
    required Widget toggle,
    required List<Widget> options,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ThemeSizesConfig.spaceMd,
      children: alignRight ? [...options.reversed, toggle] : [toggle, ...options],
    );
  }

  Widget _stack({
    required Widget toggle,
    required List<Widget> options,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: ThemeSizesConfig.spaceMd,
      children: [toggle, ...options],
    );
  }
}
