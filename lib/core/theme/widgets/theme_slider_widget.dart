import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';

class ThemeSliderWidget extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final String semanticLabel;
  final ValueChanged<double> onChanged;

  const ThemeSliderWidget({
    required this.value,
    required this.min,
    required this.max,
    required this.semanticLabel,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
            activeColor: ThemeColorsConfig.secondary,
            inactiveColor: ThemeColorsConfig.disabled,
            thumbColor: ThemeColorsConfig.secondary,
            label: semanticLabel,
            semanticFormatterCallback: _percent,
          ),
        ),
        SizedBox(
          width: ThemeSizesConfig.settingsValueWidth,
          child: Text(_percent(value), style: ThemeTypographyConfig.label, textAlign: TextAlign.end),
        ),
      ],
    );
  }

  String _percent(double value) {
    return '${(value * 100).round()}%';
  }
}
