import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/game/mood/configs/mood_texts_config.dart';
import 'package:skooland/game/mood/models/mood_category_model.dart';
import 'package:skooland/game/mood/widgets/mood_picker_widget.dart';

void main() {
  Future<List<String>> pump(WidgetTester tester, {String mood = '', int tone = 0}) async {
    final List<String> events = [];
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoodPickerWidget(
            mood: mood,
            tone: tone,
            onSelect: (String value, int selectedTone) {
              events.add('$value:$selectedTone');
            },
            onClear: () {
              events.add('clear');
            },
            onClose: () {
              events.add('close');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return events;
  }

  testWidgets('escolhe um emoji da categoria aberta', (WidgetTester tester) async {
    final List<String> events = await pump(tester);
    await tester.tap(find.bySemanticsLabel('😀'));
    await tester.tap(find.bySemanticsLabel(MoodCategory.animals.label));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('😀'), findsNothing);
    expect(events, ['😀:0']);
  });

  testWidgets('segurar mostra os tons e o tom escolhido vira o padrão', (WidgetTester tester) async {
    final List<String> events = await pump(tester);
    await tester.tap(find.bySemanticsLabel(MoodCategory.gestures.label));
    await tester.pumpAndSettle();
    final Finder wave = find.bySemanticsLabel('👋');
    await tester.scrollUntilVisible(wave, 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(wave);
    await tester.pumpAndSettle();
    await tester.longPress(wave);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(MoodTextsConfig.tones), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('👋🏽'));
    expect(events, ['👋🏽:3']);
  });

  testWidgets('o X limpa o humor e tocar fora fecha', (WidgetTester tester) async {
    final List<String> events = await pump(tester, mood: '😎');
    expect(find.text('😎'), findsWidgets);
    await tester.tap(find.bySemanticsLabel(MoodTextsConfig.clear));
    await tester.tapAt(const Offset(40, 360));
    expect(events, ['clear', 'close']);
  });
}
