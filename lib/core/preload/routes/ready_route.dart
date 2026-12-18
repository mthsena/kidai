import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../theme/configs/theme_sizes_config.dart';
import '../widgets/ready_gate_widget.dart';

class ReadyRoute<T> extends PageRoute<T> {
  final Widget Function(VoidCallback onReady) builder;
  final ValueNotifier<bool> _ready = ValueNotifier<bool>(false);
  final Completer<void> _shown = Completer<void>();

  ReadyRoute({
    required this.builder,
  });

  Future<void> get shown {
    return _shown.future;
  }

  @override
  bool get opaque {
    return false;
  }

  @override
  Color get barrierColor {
    return const Color(0x00000000);
  }

  @override
  String get barrierLabel {
    return '';
  }

  @override
  bool get maintainState {
    return true;
  }

  @override
  Duration get transitionDuration {
    return Duration.zero;
  }

  @override
  Duration get reverseTransitionDuration {
    return ThemeSizesConfig.motionLong;
  }

  @override
  RoutePopDisposition get popDisposition {
    if (!_ready.value) {
      return RoutePopDisposition.doNotPop;
    }
    return super.popDisposition;
  }

  void _markReady() {
    _ready.value = true;
  }

  void _show() {
    if (_shown.isCompleted || !isActive) {
      return;
    }
    overlayEntries.first.opaque = true;
    _shown.complete();
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return ReadyGateWidget(ready: _ready, onShown: _show, child: builder(_markReady));
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return FadeTransition(opacity: animation, child: child);
  }

  @override
  void dispose() {
    _ready.dispose();
    super.dispose();
  }
}
