import 'package:flutter/foundation.dart';

abstract final class ThemeFeedbackConfig {
  static VoidCallback onTap = _silent;

  static void _silent() {}
}
