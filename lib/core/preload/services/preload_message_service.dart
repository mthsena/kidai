import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../configs/preload_config.dart';

class PreloadMessageService {
  final List<String> messages;
  final ValueNotifier<String> message;
  Timer _timer = Timer(Duration.zero, () {});
  int _index = 0;

  PreloadMessageService({
    required this.messages,
  }) : message = ValueNotifier<String>(messages.first);

  void start() {
    _timer.cancel();
    _timer = Timer.periodic(PreloadConfig.messageInterval, _next);
  }

  void _next(Timer timer) {
    _index = (_index + 1) % messages.length;
    message.value = messages[_index];
  }

  void dispose() {
    _timer.cancel();
    message.dispose();
  }
}
