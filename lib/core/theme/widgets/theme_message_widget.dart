import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_icons_config.dart';
import '../configs/theme_sizes_config.dart';
import '../configs/theme_typography_config.dart';
import 'theme_glass_widget.dart';

class ThemeMessageWidget extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final String closeLabel;
  final VoidCallback onClose;

  const ThemeMessageWidget({
    required this.icon,
    required this.color,
    required this.text,
    required this.closeLabel,
    required this.onClose,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: ThemeGlassWidget(
        borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusLg),
        child: Padding(
          padding: const EdgeInsets.only(left: ThemeSizesConfig.spaceMd),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: ThemeSizesConfig.spaceSm,
            children: [
              Icon(icon, size: ThemeSizesConfig.iconSize, color: color),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: ThemeSizesConfig.spaceSm),
                  child: Text(text, style: ThemeTypographyConfig.label, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ),
              Semantics(
                container: true,
                label: closeLabel,
                button: true,
                excludeSemantics: true,
                child: InkResponse(
                  onTap: onClose,
                  radius: ThemeSizesConfig.touchTarget / 2,
                  child: const SizedBox.square(
                    dimension: ThemeSizesConfig.touchTarget,
                    child: Icon(
                      ThemeIconsConfig.x,
                      size: ThemeSizesConfig.messageCloseIconSize,
                      color: ThemeColorsConfig.inkSoft,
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
