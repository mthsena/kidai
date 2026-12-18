import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/configs/theme_sizes_config.dart';

class ReadyGateWidget extends StatelessWidget {
  final ValueListenable<bool> ready;
  final VoidCallback onShown;
  final Widget child;

  const ReadyGateWidget({
    required this.ready,
    required this.onShown,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder<bool>(
      valueListenable: ready,
      child: child,
      builder: (BuildContext context, bool isReady, Widget? screen) {
        return AbsorbPointer(
          absorbing: !isReady,
          child: ExcludeSemantics(
            excluding: !isReady,
            child: AnimatedOpacity(
              opacity: isReady ? 1 : 0,
              duration: reduced ? Duration.zero : ThemeSizesConfig.motionLong,
              curve: Curves.easeOut,
              onEnd: onShown,
              child: screen,
            ),
          ),
        );
      },
    );
  }
}
