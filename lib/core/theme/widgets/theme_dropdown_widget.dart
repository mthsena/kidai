import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_icons_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';

class ThemeDropdownWidget<T> extends StatelessWidget {
  final T value;
  final List<T> options;
  final String Function(T option) labelOf;
  final String semanticLabel;
  final ValueChanged<T> onChanged;

  const ThemeDropdownWidget({
    required this.value,
    required this.options,
    required this.labelOf,
    required this.semanticLabel,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ThemeColorsConfig.surface,
          borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusSm),
          border: Border.all(color: ThemeColorsConfig.outline, width: ThemeSizesConfig.borderWidth),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ThemeSizesConfig.spaceMd),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              isDense: true,
              icon: const Icon(
                ThemeIconsConfig.chevronDown,
                size: ThemeSizesConfig.iconSize,
                color: ThemeColorsConfig.ink,
              ),
              dropdownColor: ThemeColorsConfig.white,
              borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusSm),
              style: ThemeTypographyConfig.label,
              padding: const EdgeInsets.symmetric(vertical: ThemeSizesConfig.spaceSm),
              onChanged: _select,
              selectedItemBuilder: (BuildContext context) {
                return [
                  for (final T option in options)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(labelOf(option), style: ThemeTypographyConfig.label),
                    ),
                ];
              },
              items: [
                for (final T option in options)
                  DropdownMenuItem<T>(
                    value: option,
                    child: Text(
                      labelOf(option),
                      style: ThemeTypographyConfig.label.copyWith(
                        color: option == value ? ThemeColorsConfig.secondary : ThemeColorsConfig.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _select(T? option) {
    if (option == null) {
      return;
    }
    onChanged(option);
  }
}
