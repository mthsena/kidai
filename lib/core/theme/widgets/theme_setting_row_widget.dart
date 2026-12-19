import 'package:material_ui/material_ui.dart';

import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';

class ThemeSettingRowWidget extends StatelessWidget {
  final String label;
  final String hint;
  final Widget control;

  const ThemeSettingRowWidget({
    required this.label,
    required this.hint,
    required this.control,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ThemeSizesConfig.touchTarget),
      child: Row(
        spacing: ThemeSizesConfig.spaceMd,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: ThemeTypographyConfig.label),
                if (hint.isNotEmpty) ...[
                  Text(hint, style: ThemeTypographyConfig.caption),
                ],
              ],
            ),
          ),
          SizedBox(
            width: ThemeSizesConfig.settingsControlWidth,
            child: Align(alignment: Alignment.centerRight, child: control),
          ),
        ],
      ),
    );
  }
}
