import 'package:material_ui/material_ui.dart';

import '../configs/theme_scale_config.dart';

class ThemeScaleWidget extends StatelessWidget {
  final Widget child;

  const ThemeScaleWidget({
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final MediaQueryData data = MediaQuery.of(context);
    final double scale = ThemeScaleConfig.scaleOf(size: data.size);
    final Size size = data.size / scale;
    return MediaQuery(
      data: data.copyWith(
        size: size,
        devicePixelRatio: data.devicePixelRatio * scale,
        padding: data.padding / scale,
        viewPadding: data.viewPadding / scale,
        viewInsets: data.viewInsets / scale,
        systemGestureInsets: data.systemGestureInsets / scale,
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(size: size, child: child),
      ),
    );
  }
}
