import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/render/services/render_orbit_camera_service.dart';
import 'package:skooland/game/world/configs/world_scene_config.dart';
import 'package:three_js/three_js.dart' as three;

void main() {
  late RenderOrbitCameraService service;
  late three.PerspectiveCamera camera;
  final three.Vector3 target = three.Vector3(
    WorldSceneConfig.avatarX,
    WorldSceneConfig.cameraTargetHeight,
    WorldSceneConfig.avatarZ,
  );

  Future<void> setup(WidgetTester tester) async {
    final GlobalKey<three.PeripheralsState> key = GlobalKey<three.PeripheralsState>();
    await tester.pumpWidget(
      MaterialApp(
        home: three.Peripherals(
          key: key,
          builder: (BuildContext context) {
            return const ColoredBox(color: Colors.white);
          },
        ),
      ),
    );
    service = RenderOrbitCameraService();
    camera = service.buildCamera(orbit: WorldSceneConfig.orbit, aspect: 4 / 3);
    service.attachControls(orbit: WorldSceneConfig.orbit, camera: camera, listenableKey: key, reducedMotion: false);
    addTearDown(service.dispose);
  }

  double distance() {
    return camera.position.distanceTo(target);
  }

  testWidgets('a rodinha funciona no arraste com os dois botões e respeita os limites do mapa', (
    WidgetTester tester,
  ) async {
    await setup(tester);
    for (final int button in [kPrimaryMouseButton, kSecondaryMouseButton]) {
      final TestGesture drag = await tester.startGesture(
        const Offset(300, 250),
        kind: PointerDeviceKind.mouse,
        buttons: button,
      );
      await drag.moveBy(const Offset(40, 0));
      final double angle = service.yaw;
      for (final double direction in [-1.0, 1.0]) {
        for (int i = 0; i < 20; i++) {
          await tester.sendEventToBinding(
            PointerScrollEvent(position: const Offset(340, 250), scrollDelta: Offset(0, direction * 100)),
          );
          service.update(delta: 0.1);
        }
        expect(distance(), closeTo(direction < 0 ? 3.4 : 7.4, 0.001));
        expect(service.yaw, closeTo(angle, 0.001));
      }
      await drag.moveBy(const Offset(30, 0));
      expect(service.yaw, isNot(closeTo(angle, 0.001)));
      await drag.up();
    }
  });

  testWidgets('passa de arraste para pinça e volta a girar com o dedo restante', (WidgetTester tester) async {
    await setup(tester);
    final TestGesture first = await tester.startGesture(const Offset(200, 250));
    await first.moveBy(const Offset(50, 0));
    final double initial = distance();
    final double angle = service.yaw;
    final TestGesture second = await tester.startGesture(const Offset(400, 250));
    await second.moveBy(const Offset(50, 0));
    service.update(delta: 0.1);
    expect(distance(), lessThan(initial));
    expect(service.yaw, isNot(closeTo(angle, 0.001)));
    await first.up();
    final double afterPinch = service.yaw;
    await second.moveBy(const Offset(20, 0));
    expect(service.yaw, isNot(closeTo(afterPinch, 0.001)));
    await second.up();
  });
}
