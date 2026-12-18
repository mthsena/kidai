import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/game/world/models/world_stick_model.dart';
import 'package:skooland/game/world/widgets/world_joystick_widget.dart';

void main() {
  testWidgets('envia a direção ao arrastar e zera ao soltar', (WidgetTester tester) async {
    final List<Offset> values = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: WorldJoystickWidget(
            stick: WorldStickModel.center,
            onChanged: (double x, double y) {
              values.add(Offset(x, y));
            },
          ),
        ),
      ),
    );
    final TestGesture gesture = await tester.startGesture(tester.getCenter(find.byType(WorldJoystickWidget)));
    await gesture.moveBy(const Offset(0, -20));
    await gesture.moveBy(const Offset(0, -200));
    await tester.pump();
    expect(values.last.dx, closeTo(0, 0.001));
    expect(values.last.dy, closeTo(1, 0.001));
    await gesture.up();
    await tester.pump();
    expect(values.last, Offset.zero);
  });
}
