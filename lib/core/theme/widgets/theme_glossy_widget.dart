import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';
import '../configs/theme_sizes_config.dart';

class ThemeGlossyWidget extends StatelessWidget {
  final Color color;
  final double radius;
  final double depth;
  final bool pressed;
  final bool hovered;
  final Widget child;

  const ThemeGlossyWidget({
    required this.color,
    required this.radius,
    required this.depth,
    required this.pressed,
    required this.hovered,
    required this.child,
    super.key,
  });

  Color _shade(double amount) {
    final HSLColor hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0, 1).toDouble()).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.all(Radius.circular(radius));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _shade(-ThemeSizesConfig.glossDarken),
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: ThemeColorsConfig.shadow,
            blurRadius: ThemeSizesConfig.shadowBlur,
            offset: Offset(0, ThemeSizesConfig.shadowOffset),
          ),
        ],
      ),
      child: AnimatedPadding(
        duration: ThemeSizesConfig.motionPress,
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          top: pressed ? depth - ThemeSizesConfig.pressedDepth : 0,
          bottom: pressed ? ThemeSizesConfig.pressedDepth : depth,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _shade(ThemeSizesConfig.glossLighten + (hovered ? ThemeSizesConfig.hoverLighten : 0)),
                _shade(hovered ? ThemeSizesConfig.hoverLighten : 0),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [ThemeColorsConfig.highlight, ThemeColorsConfig.highlightClear],
                      stops: [0, 0.5],
                    ),
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
