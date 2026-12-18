import 'package:material_ui/material_ui.dart';
import 'package:three_js/three_js.dart' as three;

class RenderOrbitControls extends three.OrbitControls {
  RenderOrbitControls({
    required three.Camera camera,
    required GlobalKey<three.PeripheralsState> listenableKey,
  }) : super(camera, listenableKey) {
    touches['TWO'] = three.Touch.dollyRotate;
  }

  @override
  void onMouseWheel(Object? event) {
    if (enabled && enableZoom && state == three.OrbitState.rotate) {
      handleMouseWheel(event);
      return;
    }
    super.onMouseWheel(event);
  }

  @override
  void trackPointer(Object? event) {
    super.trackPointer(event);
    if (event is! three.WebPointerEvent) {
      return;
    }
    for (int i = 0; i < pointers.length; i++) {
      final Object? pointer = pointers[i];
      if (pointer is three.WebPointerEvent && pointer.pointerId == event.pointerId) {
        pointers[i] = event;
        break;
      }
    }
  }

  @override
  void onPointerUp(Object? event) {
    super.onPointerUp(event);
    if (pointers.length == 1) {
      final Object? remaining = pointers.first;
      if (remaining is three.WebPointerEvent && remaining.pointerType == 'touch') {
        onTouchStart(remaining);
      }
    }
  }

  @override
  void onPointerCancel(Object? event) {
    onPointerUp(event);
  }
}
