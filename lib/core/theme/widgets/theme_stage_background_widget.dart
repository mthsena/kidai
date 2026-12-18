import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../configs/theme_background_config.dart';
import '../configs/theme_colors_config.dart';

class ThemeStageBackgroundWidget extends StatelessWidget {
  final Widget child;

  const ThemeStageBackgroundWidget({
    required this.child,
    super.key,
  });

  Widget _build(BuildContext context, BoxConstraints constraints) {
    const Offset point = ThemeBackgroundConfig.pedestalPoint;
    const Offset anchor = ThemeBackgroundConfig.pedestalAnchor;
    const double aspect = ThemeBackgroundConfig.characterAspect;
    final double width = constraints.maxWidth;
    final double height = constraints.maxHeight;
    final double imageWidth = [
      anchor.dx * width / point.dx,
      (1 - anchor.dx) * width / (1 - point.dx),
      anchor.dy * height * aspect / point.dy,
      (1 - anchor.dy) * height * aspect / (1 - point.dy),
    ].reduce(math.max);
    final double imageHeight = imageWidth / aspect;
    return Stack(
      children: [
        Positioned(
          left: anchor.dx * width - point.dx * imageWidth,
          top: anchor.dy * height - point.dy * imageHeight,
          width: imageWidth,
          height: imageHeight,
          child: Image.asset(ThemeBackgroundConfig.character, fit: BoxFit.fill),
        ),
        Positioned.fill(child: child),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ThemeColorsConfig.sky,
      child: SizedBox.expand(
        child: LayoutBuilder(builder: _build),
      ),
    );
  }
}
