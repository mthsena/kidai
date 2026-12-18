import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/game/character/models/character_animation_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';
import 'package:skooland/game/mood/configs/mood_texts_config.dart';
import 'package:skooland/game/world/configs/world_hud_config.dart';
import 'package:skooland/game/world/configs/world_texts_config.dart';
import 'package:skooland/game/world/models/world_buff_model.dart';
import 'package:skooland/game/world/models/world_minimap_model.dart';
import 'package:skooland/game/world/models/world_stick_model.dart';
import 'package:skooland/game/world/widgets/world_action_button_widget.dart';
import 'package:skooland/game/world/widgets/world_buff_widget.dart';
import 'package:skooland/game/world/widgets/world_control_button_widget.dart';
import 'package:skooland/game/world/widgets/world_hud_widget.dart';
import 'package:skooland/game/world/widgets/world_joystick_widget.dart';
import 'package:skooland/game/world/widgets/world_player_card_widget.dart';

void main() {
  Future<List<String>> pumpHud({
    required WidgetTester tester,
    required bool isEmoteMenuOpen,
    bool isSystemMenuOpen = true,
    Set<CharacterAnimation> pressedActions = const {},
    bool isActionPressed = false,
    bool isRunning = false,
    List<String> moods = const [],
    List<WorldBuff> buffs = const [],
  }) async {
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorldHudWidget(
            skin: CharacterSkin.boy01,
            nickname: 'Menino',
            moods: moods,
            isMoodPressed: false,
            minimap: ValueNotifier<WorldMinimapModel>(WorldMinimapModel.origin),
            minimapProps: const [],
            isRunning: isRunning,
            buffs: buffs,
            isActionPressed: isActionPressed,
            pressedActions: pressedActions,
            stick: ValueNotifier<WorldStickModel>(const WorldStickModel(x: 0, y: 1, touching: false)),
            isTransparent: false,
            showDevelopmentButtons: false,
            onActionHold: () {
              events.add('hold');
            },
            onActionTap: () {
              events.add('tap');
            },
            onActionLongPress: () {
              events.add('long');
            },
            onActionRelease: () {
              events.add('release');
            },
            onToggleTransparent: () {
              events.add('transparent');
            },
            onOpenSound: () {
              events.add('sound');
            },
            isEmoteMenuOpen: isEmoteMenuOpen,
            isSystemMenuOpen: isSystemMenuOpen,
            onToggleSystemMenu: () {
              events.add('menu');
            },
            onToggleEmotes: () {
              events.add('emotes');
            },
            onOpenMood: () {
              events.add('mood');
            },
            isPerformanceVisible: false,
            onTogglePerformance: () {},
            isCrowdActive: false,
            onToggleCrowd: () {},
            onStickChanged: (double x, double y) {},
            onActionPressStart: (CharacterAnimation action) {
              events.add(action.clipName);
            },
            onActionPressEnd: (CharacterAnimation action) {
              events.add('${action.clipName}_end');
            },
            onExitToSelection: () {
              events.add('exit');
            },
          ),
        ),
      ),
    );
    return events;
  }

  testWidgets('o botão de ação pula no toque e alterna a corrida ao segurar', (WidgetTester tester) async {
    final List<String> events = await pumpHud(tester: tester, isEmoteMenuOpen: false);
    final Finder action = find.byType(WorldActionButtonWidget);
    await tester.tap(action);
    await tester.longPress(action);
    await tester.tap(find.bySemanticsLabel(WorldTextsConfig.emotes));
    expect(events, ['hold', 'tap', 'hold', 'release', 'long', 'release', 'emotes']);
    expect(find.bySemanticsLabel('${CharacterAnimation.wave.label} (2)'), findsNothing);
  });

  testWidgets('direcional e ação têm a mesma bolinha alinhada nos cantos de baixo', (WidgetTester tester) async {
    await pumpHud(tester: tester, isEmoteMenuOpen: false, isSystemMenuOpen: false);
    final Size joystick = tester.getSize(find.byType(WorldJoystickWidget));
    final Size action = tester.getSize(find.byType(WorldActionButtonWidget));
    expect(joystick, action);
    final Iterable<Size> balls = [
      ...tester.widgetList<WorldControlButtonWidget>(find.byType(WorldControlButtonWidget)).map((
        WorldControlButtonWidget button,
      ) {
        return Size.square(button.size);
      }),
    ];
    expect(balls.toSet(), {const Size.square(WorldHudConfig.buttonSize)});
    expect(
      tester.getCenter(find.byType(WorldJoystickWidget)).dy,
      tester.getCenter(find.byType(WorldActionButtonWidget)).dy,
    );
  });

  testWidgets('mapa, menu e emotes ficam empilhados e os emotes abrem para a esquerda', (WidgetTester tester) async {
    final List<String> events = await pumpHud(tester: tester, isEmoteMenuOpen: true);
    final Finder wave = find.bySemanticsLabel('${CharacterAnimation.wave.label} (2)');
    final Finder close = find.bySemanticsLabel(WorldTextsConfig.closeEmotes);
    final Finder menu = find.bySemanticsLabel(WorldTextsConfig.closeMenu);
    final Finder map = find.bySemanticsLabel(WorldTextsConfig.minimap);
    expect(tester.getCenter(menu).dy, greaterThan(tester.getCenter(map).dy));
    expect(tester.getCenter(close).dy, greaterThan(tester.getCenter(menu).dy));
    expect(tester.getCenter(wave).dx, lessThan(tester.getCenter(close).dx));
    expect(tester.getCenter(wave).dy, tester.getCenter(close).dy);
    for (int index = 0; index < CharacterAnimation.emotes.length; index++) {
      final CharacterAnimation emote = CharacterAnimation.emotes[index];
      expect(find.bySemanticsLabel('${emote.label} (${index + 2})'), findsOneWidget);
    }
    await tester.tap(wave);
    expect(events, ['wave', 'wave_end']);
  });

  testWidgets('não mostra nome no topo e volta para a seleção de personagens', (WidgetTester tester) async {
    final List<String> events = await pumpHud(tester: tester, isEmoteMenuOpen: false);
    expect(find.text('Raposa_Azul'), findsNothing);
    final Finder menu = find.bySemanticsLabel(WorldTextsConfig.closeMenu);
    final Finder back = find.bySemanticsLabel(WorldTextsConfig.backToSelection);
    expect(tester.getCenter(back).dx, lessThan(tester.getCenter(menu).dx));
    await tester.tap(find.bySemanticsLabel(WorldTextsConfig.backToSelection));
    expect(events, ['exit']);
  });

  testWidgets('mostra pressionado o que o teclado aperta e o direcional acompanha', (WidgetTester tester) async {
    await pumpHud(
      tester: tester,
      isEmoteMenuOpen: false,
      pressedActions: {CharacterAnimation.jump, CharacterAnimation.wave},
      isSystemMenuOpen: false,
    );
    await tester.pumpAndSettle();
    final Iterable<WorldControlButtonWidget> buttons = tester.widgetList<WorldControlButtonWidget>(
      find.byType(WorldControlButtonWidget),
    );
    expect(
      buttons.where((WorldControlButtonWidget button) {
        return button.pressed;
      }).length,
      1,
    );
    final WorldActionButtonWidget action = tester.widget<WorldActionButtonWidget>(
      find.byType(WorldActionButtonWidget),
    );
    expect(action.pressed, isTrue);
    final WorldJoystickWidget joystick = tester.widget<WorldJoystickWidget>(find.byType(WorldJoystickWidget));
    expect(joystick.stick.y, 1);
  });
  testWidgets('o buff de corrida aparece embaixo do card só com a corrida ligada', (WidgetTester tester) async {
    await pumpHud(tester: tester, isEmoteMenuOpen: false, isRunning: true, buffs: [WorldBuff.running]);
    await tester.pumpAndSettle();
    final Finder buff = find.byType(WorldBuffWidget);
    expect(buff, findsOneWidget);
    expect(tester.getCenter(buff).dy, greaterThan(tester.getCenter(find.byType(WorldPlayerCardWidget)).dy));
    await pumpHud(tester: tester, isEmoteMenuOpen: false);
    await tester.pumpAndSettle();
    expect(buff, findsNothing);
  });

  testWidgets('os buffs seguem a ordem de ativação, o mais antigo à esquerda', (WidgetTester tester) async {
    await pumpHud(
      tester: tester,
      isEmoteMenuOpen: false,
      moods: ['😎', '🐶'],
      buffs: [WorldBuff.mood, WorldBuff.running],
    );
    await tester.pumpAndSettle();
    final Finder mood = find.bySemanticsLabel('${MoodTextsConfig.current}: 😎');
    final Finder running = find.bySemanticsLabel(WorldTextsConfig.runningBuff);
    final Finder dog = find.bySemanticsLabel('${MoodTextsConfig.current}: 🐶');
    expect(tester.getCenter(mood).dx, lessThan(tester.getCenter(dog).dx));
    expect(tester.getCenter(dog).dx, lessThan(tester.getCenter(running).dx));
  });

  testWidgets('o humor é a primeira opção dos emotes e aparece como buff', (WidgetTester tester) async {
    final List<String> events = await pumpHud(
      tester: tester,
      isEmoteMenuOpen: true,
      moods: ['😎'],
      buffs: [WorldBuff.mood],
    );
    await tester.pumpAndSettle();
    final Finder mood = find.bySemanticsLabel('${MoodTextsConfig.open} (1)');
    final Finder wave = find.bySemanticsLabel('${CharacterAnimation.wave.label} (2)');
    final Finder close = find.bySemanticsLabel(WorldTextsConfig.closeEmotes);
    expect(tester.getCenter(mood).dx, lessThan(tester.getCenter(close).dx));
    expect(tester.getCenter(mood).dx, greaterThan(tester.getCenter(wave).dx));
    expect(find.text('😎'), findsOneWidget);
    await tester.tap(mood);
    expect(events, ['mood']);
  });
}
