import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';
import 'theme_glass_scope_widget.dart';

class ThemePanelWidget extends StatelessWidget {
  final Widget child;

  const ThemePanelWidget({
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const BorderRadius radius = BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusXl));
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: reducedMotion ? Duration.zero : ThemeSizesConfig.motionMedium,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, ThemeSizesConfig.panelRise * (1 - value)),
            child: child,
          ),
        );
      },
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: ThemeColorsConfig.shadow,
              blurRadius: ThemeSizesConfig.shadowBlur,
              offset: Offset(0, ThemeSizesConfig.shadowOffset),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            enabled: ThemeGlassScopeWidget.blurredOf(context),
            filter: ImageFilter.blur(sigmaX: ThemeSizesConfig.glassBlur, sigmaY: ThemeSizesConfig.glassBlur),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ThemeGlassScopeWidget.glassOf(context),
                borderRadius: radius,
                border: Border.all(color: ThemeColorsConfig.glassBorder, width: ThemeSizesConfig.panelRim),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
