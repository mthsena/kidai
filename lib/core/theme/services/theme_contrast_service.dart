import 'package:material_ui/material_ui.dart';

class ThemeContrastService {
  static const double luminanceOffset = 0.05;
  static const double minimumTextRatio = 4.5;
  static const double minimumLargeTextRatio = 3;

  double ratio({
    required Color foreground,
    required Color background,
  }) {
    final double first = foreground.computeLuminance();
    final double second = background.computeLuminance();
    final double lighter = first > second ? first : second;
    final double darker = first > second ? second : first;
    return (lighter + luminanceOffset) / (darker + luminanceOffset);
  }
}
