import 'package:flutter_angle/desktop/lib_egl.dart';
import 'package:three_js/three_js.dart' as three;

class RenderViewerService {
  void dispose({
    required three.ThreeJS threeJs,
  }) {
    threeJs.dispose();
    EGL();
  }

  void pause({
    required three.ThreeJS threeJs,
  }) {
    threeJs.ticker?.muted = true;
  }

  void resume({
    required three.ThreeJS threeJs,
  }) {
    threeJs.clock.getDelta();
    threeJs.ticker?.muted = false;
  }
}
