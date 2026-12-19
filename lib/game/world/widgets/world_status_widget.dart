import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glass_scope_widget.dart';
import '../configs/world_hud_config.dart';

class WorldStatusWidget extends StatelessWidget {
  final Widget child;
  final String semanticLabel;

  const WorldStatusWidget({
    required this.child,
    required this.semanticLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: ThemeSizesConfig.motionMedium,
          curve: Curves.easeOutBack,
          builder: _scale,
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
                enabled: ThemeGlassScopeWidget.blurredOf(context),
                filter: ImageFilter.blur(sigmaX: ThemeSizesConfig.glassBlur, sigmaY: ThemeSizesConfig.glassBlur),
                child: Container(
                  width: WorldHudConfig.buttonSize,
                  height: WorldHudConfig.buttonSize,
                  decoration: BoxDecoration(
                    color: ThemeGlassScopeWidget.glassOf(context),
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
    );
  }

  Widget _scale(BuildContext context, double value, Widget? child) {
    return Transform.scale(scale: value, child: child);
  }
}
