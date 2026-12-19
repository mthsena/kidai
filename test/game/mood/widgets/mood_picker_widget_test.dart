import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/game/mood/configs/mood_texts_config.dart';
import 'package:skooland/game/mood/widgets/mood_picker_widget.dart';

void main() {
  Future<List<String>> pump(WidgetTester tester, {List<String> moods = const [], int tone = 0}) async {
    final List<String> events = [];
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoodPickerWidget(
            moods: moods,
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

  testWidgets('mostra todos os emojis numa lista só, sem abas, com rolagem', (WidgetTester tester) async {
    final List<String> events = await pump(tester);
    await tester.tap(find.bySemanticsLabel('😀'));
    final Finder dragon = find.bySemanticsLabel('🐲');
    await tester.scrollUntilVisible(dragon, 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(dragon, findsOneWidget);
    expect(events, ['😀:0']);
  });

  testWidgets('segurar mostra os tons e o tom escolhido vira o padrão', (WidgetTester tester) async {
    final List<String> events = await pump(tester);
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

  testWidgets('Limpar humor limpa e tocar fora fecha', (WidgetTester tester) async {
    final List<String> events = await pump(tester, moods: ['😎']);
    expect(find.text('😎'), findsWidgets);
    await tester.tap(find.bySemanticsLabel(MoodTextsConfig.clear));
    await tester.tapAt(const Offset(40, 360));
    expect(events, ['clear', 'close']);
  });
}
