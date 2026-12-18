import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/game/character/models/character_animation_model.dart';
import 'package:kidai/game/world/configs/world_texts_config.dart';
import 'package:kidai/game/world/widgets/world_hud_widget.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<String>> pumpHud({
    required WidgetTester tester,
    required bool isEmoteMenuOpen,
  }) async {
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorldHudWidget(
            isRunning: false,
            isTransparent: false,
            showDevelopmentButtons: false,
            onToggleRun: () {
              events.add('run');
            },
            onToggleTransparent: () {
              events.add('transparent');
            },
            isEmoteMenuOpen: isEmoteMenuOpen,
            onToggleEmotes: () {
              events.add('emotes');
            },
            isTouring: false,
            isPerformanceVisible: false,
            onToggleTour: () {},
            onTogglePerformance: () {},
            onStickChanged: (double x, double y) {},
            onAction: (CharacterAnimation action) {
              events.add(action.clipName);
            },
            onOpenStyleGuide: () {},
            onOpenCharacterPreview: () {},
          ),
        ),
      ),
    );
    return events;
  }

  testWidgets('correr, pular e emotes respondem a um toque', (WidgetTester tester) async {
    final List<String> events = await pumpHud(tester: tester, isEmoteMenuOpen: false);
    await tester.tap(find.bySemanticsLabel(WorldTextsConfig.runOn));
    await tester.tap(find.bySemanticsLabel(WorldTextsConfig.jump));
    await tester.tap(find.bySemanticsLabel(WorldTextsConfig.emotes));
    expect(events, ['run', 'jump', 'emotes']);
    expect(find.bySemanticsLabel('${CharacterAnimation.wave.label} (1)'), findsNothing);
  });

  testWidgets('o menu de emotes abre para cima do botão e toca o emote escolhido', (WidgetTester tester) async {
    final List<String> events = await pumpHud(tester: tester, isEmoteMenuOpen: true);
    final Finder wave = find.bySemanticsLabel('${CharacterAnimation.wave.label} (1)');
    final Finder close = find.bySemanticsLabel(WorldTextsConfig.closeEmotes);
    expect(tester.getCenter(wave).dy, lessThan(tester.getCenter(close).dy));
    for (int index = 0; index < CharacterAnimation.emotes.length; index++) {
      final CharacterAnimation emote = CharacterAnimation.emotes[index];
      expect(find.bySemanticsLabel('${emote.label} (${index + 1})'), findsOneWidget);
    }
    await tester.tap(wave);
    expect(events, ['wave']);
  });
}
