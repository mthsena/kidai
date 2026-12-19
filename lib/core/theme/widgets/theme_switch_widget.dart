import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';

class ThemeSwitchWidget extends StatelessWidget {
  final bool value;
  final String semanticLabel;
  final ValueChanged<bool> onChanged;

  const ThemeSwitchWidget({
    required this.value,
    required this.semanticLabel,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: ThemeColorsConfig.white,
        activeTrackColor: ThemeColorsConfig.secondary,
        inactiveThumbColor: ThemeColorsConfig.white,
        inactiveTrackColor: ThemeColorsConfig.disabled,
        trackOutlineColor: const WidgetStatePropertyAll<Color>(ThemeColorsConfig.highlightClear),
      ),
    );
  }
}
