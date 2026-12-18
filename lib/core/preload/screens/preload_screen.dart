import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../env/configs/env_config.dart';
import '../../injection/configs/injection_config.dart';
import '../../theme/configs/theme_colors_config.dart';
import '../configs/preload_config.dart';
import '../configs/preload_texts_config.dart';
import '../models/preload_progress_model.dart';
import '../services/preload_cycle_service.dart';
import '../services/preload_version_service.dart';
import '../widgets/preload_screen_widget.dart';

class PreloadScreen extends StatefulWidget {
  final bool ready;
  final PreloadProgressModel progress;

  const PreloadScreen({
    required this.ready,
    this.progress = const PreloadProgressModel(value: 0, step: PreloadTextsConfig.preparing),
    super.key,
  });

  @override
  State<PreloadScreen> createState() {
    return _PreloadScreenState();
  }
}

class _PreloadScreenState extends State<PreloadScreen> {
  final _cycle = injection.get<PreloadCycleService>().next();
  final PreloadVersionService _version = injection.get<PreloadVersionService>();
  late final Timer _minimum;
  bool _elapsed = false;

  @override
  void initState() {
    super.initState();
    _cycle.messages.start();
    _minimum = Timer(PreloadConfig.barShine, () {
      setState(_endMinimum);
    });
  }

  void _endMinimum() {
    _elapsed = true;
    _minimum.cancel();
    if (widget.ready) {
      _cycle.messages.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _endMinimum();
    }
  }

  @override
  void didUpdateWidget(PreloadScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready && _elapsed) {
      _cycle.messages.stop();
    }
  }

  @override
  void dispose() {
    _minimum.cancel();
    _cycle.messages.dispose();
    super.dispose();
  }

  Widget _buildContent(BuildContext context, Widget? child) {
    return PreloadScreenWidget(
      background: _cycle.background,
      title: EnvConfig.appTitle,
      progress: widget.progress,
      message: _cycle.messages.message.value,
      version: _version.version.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final bool finished = widget.ready && _elapsed;
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : PreloadConfig.fadeOut,
      child: finished
          ? const SizedBox.shrink()
          : BlockSemantics(
              child: AbsorbPointer(
                child: Material(
                  color: ThemeColorsConfig.sceneLoading,
                  child: ListenableBuilder(
                    listenable: Listenable.merge([_cycle.messages.message, _version.version]),
                    builder: _buildContent,
                  ),
                ),
              ),
            ),
    );
  }
}
