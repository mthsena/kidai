import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../configs/world_hud_config.dart';

class WorldBuffWidget extends StatelessWidget {
  final Widget child;
  final String semanticLabel;
  final bool visible;

  const WorldBuffWidget({
    required this.child,
    required this.semanticLabel,
    required this.visible,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      excluding: !visible,
      child: Tooltip(
        message: semanticLabel,
        child: Semantics(
          label: semanticLabel,
          excludeSemantics: true,
          child: AnimatedScale(
            scale: visible ? 1 : 0,
            duration: ThemeSizesConfig.motionMedium,
            curve: visible ? Curves.easeOutBack : Curves.easeIn,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: ThemeSizesConfig.motionShort,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: ThemeColorsConfig.shadow,
                      blurRadius: ThemeSizesConfig.shadowBlur,
                      offset: Offset(0, ThemeSizesConfig.shadowOffset),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: ThemeSizesConfig.glassBlur, sigmaY: ThemeSizesConfig.glassBlur),
                    child: Container(
                      width: WorldHudConfig.buttonSize,
                      height: WorldHudConfig.buttonSize,
                      decoration: BoxDecoration(
                        color: ThemeColorsConfig.glass,
                        shape: BoxShape.circle,
                        border: Border.all(color: ThemeColorsConfig.secondary, width: ThemeSizesConfig.borderWidth),
                      ),
                      child: Center(
                        child: IconTheme(
                          data: const IconThemeData(
                            size: WorldHudConfig.buttonIconSize,
                            color: ThemeColorsConfig.secondary,
                          ),
                          child: child,
                        ),
                      ),
                    ),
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
