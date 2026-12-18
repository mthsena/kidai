import 'package:material_ui/material_ui.dart';

import '../configs/theme_colors_config.dart';

class ThemeBackgroundWidget extends StatelessWidget {
  final String asset;
  final Alignment alignment;
  final Widget child;

  const ThemeBackgroundWidget({
    required this.asset,
    required this.child,
    this.alignment = Alignment.center,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ThemeColorsConfig.sky,
        image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover, alignment: alignment),
      ),
      child: SizedBox.expand(child: child),
    );
  }
}
