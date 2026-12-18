import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../configs/preload_config.dart';

class PreloadMessageService {
  final List<String> messages;
  final ValueNotifier<String> message;
  Timer _timer = Timer(Duration.zero, () {});
  int _index;

  PreloadMessageService({
    required this.messages,
    int initialIndex = 0,
  }) : _index = initialIndex % messages.length,
       message = ValueNotifier<String>(messages[initialIndex % messages.length]);

  void start() {
    _timer.cancel();
    _timer = Timer.periodic(PreloadConfig.messageInterval, _next);
  }

  void _next(Timer timer) {
    _index = (_index + 1) % messages.length;
    message.value = messages[_index];
  }

  void stop() {
    _timer.cancel();
  }

  void dispose() {
    stop();
    message.dispose();
  }
}
