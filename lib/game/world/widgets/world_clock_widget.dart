import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_typography_config.dart';
import '../configs/world_hud_config.dart';

class WorldClockWidget extends StatefulWidget {
  const WorldClockWidget({
    super.key,
  });

  @override
  State<WorldClockWidget> createState() {
    return _WorldClockWidgetState();
  }
}

class _WorldClockWidgetState extends State<WorldClockWidget> {
  late final Timer _timer;
  String _time = _format(DateTime.now());

  static String _format(DateTime now) {
    final String hour = now.hour.toString().padLeft(2, '0');
    final String minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(WorldHudConfig.clockTick, _tick);
  }

  void _tick(Timer timer) {
    final String time = _format(DateTime.now());
    if (time == _time) {
      return;
    }
    setState(() {
      _time = time;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(_time, maxLines: 1, style: ThemeTypographyConfig.clock);
  }
}
