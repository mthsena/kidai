import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/game/world/configs/world_texts_config.dart';
import 'package:skooland/game/world/widgets/world_sound_panel_widget.dart';

void main() {
  testWidgets('mostra música e efeitos em porcentagem, muda os volumes e fecha', (WidgetTester tester) async {
    final List<String> events = [];
    await tester.binding.setSurfaceSize(const Size(640, 360));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorldSoundPanelWidget(
            music: 0.5,
            effects: 0.8,
            onMusicChanged: (double value) {
              events.add('music');
            },
            onEffectsChanged: (double value) {
              events.add('effects');
            },
            onClose: () {
              events.add('close');
            },
          ),
        ),
      ),
    );
    expect(find.text(WorldTextsConfig.sound), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    await tester.drag(find.byType(Slider).first, const Offset(-40, 0));
    await tester.drag(find.byType(Slider).last, const Offset(-40, 0));
    await tester.tap(find.bySemanticsLabel(WorldTextsConfig.closeSound).last);
    expect(events.toSet(), {'music', 'effects', 'close'});
    expect(events.last, 'close');
    expect(tester.takeException(), isNull);
  });
}
