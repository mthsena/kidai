import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../configs/world_hud_config.dart';

class WorldExitService {
  final ValueNotifier<int> remaining = ValueNotifier<int>(0);
  late Timer _timer;

  void start({required VoidCallback onComplete}) {
    if (remaining.value > 0) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int seconds = WorldHudConfig.exitSeconds - timer.tick;
      if (seconds > 0) {
        remaining.value = seconds;
        return;
      }
      timer.cancel();
      remaining.value = 0;
      onComplete();
    });
    remaining.value = WorldHudConfig.exitSeconds;
  }

  void cancel() {
    if (remaining.value == 0) {
      return;
    }
    _timer.cancel();
    remaining.value = 0;
  }

  void dispose() {
    if (remaining.value > 0) {
      _timer.cancel();
    }
    remaining.dispose();
  }
}
