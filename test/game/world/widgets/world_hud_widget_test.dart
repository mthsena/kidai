import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/settings/configs/settings_config.dart';
import 'package:skooland/core/settings/models/settings_hud_anchor_model.dart';
import 'package:skooland/core/settings/models/settings_hud_axis_model.dart';
import 'package:skooland/core/settings/models/settings_hud_side_model.dart';
import 'package:skooland/core/settings/models/settings_model.dart';
import 'package:skooland/core/settings/models/settings_quality_model.dart';
import 'package:skooland/features/settings/configs/settings_texts_config.dart';
import 'package:skooland/game/character/models/character_animation_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';
import 'package:skooland/game/mood/configs/mood_texts_config.dart';
import 'package:skooland/game/world/configs/world_hud_config.dart';
import 'package:skooland/game/world/configs/world_texts_config.dart';
import 'package:skooland/game/world/models/world_minimap_model.dart';
import 'package:skooland/game/world/models/world_status_model.dart';
import 'package:skooland/game/world/models/world_stick_model.dart';
import 'package:skooland/game/world/widgets/world_action_button_widget.dart';
import 'package:skooland/game/world/widgets/world_control_button_widget.dart';
import 'package:skooland/game/world/widgets/world_hud_widget.dart';
import 'package:skooland/game/world/widgets/world_joystick_widget.dart';
import 'package:skooland/game/world/widgets/world_player_card_widget.dart';
import 'package:skooland/game/world/widgets/world_status_widget.dart';

void main() {
  Future<List<String>> pumpHud({
    required WidgetTester tester,
    required bool isEmoteMenuOpen,
    bool isSystemMenuOpen = true,
    Set<CharacterAnimation> pressedActions = const {},
    bool isActionPressed = false,
    bool isRunning = false,
    List<String> moods = const [],
    List<WorldStatus> statuses = const [],
    Map<String, Object> layout = const {},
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
            statuses: statuses,
            isActionPressed: isActionPressed,
            pressedActions: pressedActions,
            stick: ValueNotifier<WorldStickModel>(const WorldStickModel(x: 0, y: 1, touching: false)),
            settings: SettingsModel.defaults(startLevel: SettingsQuality.maximum).withValues(values: layout),
            fps: ValueNotifier<int>(60),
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
            onOpenSettings: () {
              events.add('settings');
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
  testWidgets('o status de corrida aparece embaixo do card só com a corrida ligada', (WidgetTester tester) async {
    await pumpHud(tester: tester, isEmoteMenuOpen: false, isRunning: true, statuses: [WorldStatus.running]);
    await tester.pumpAndSettle();
    final Finder status = find.byType(WorldStatusWidget);
    expect(status, findsOneWidget);
    expect(tester.getCenter(status).dy, greaterThan(tester.getCenter(find.byType(WorldPlayerCardWidget)).dy));
    await pumpHud(tester: tester, isEmoteMenuOpen: false);
    await tester.pumpAndSettle();
    expect(status, findsNothing);
  });

  testWidgets('os status seguem a ordem de ativação, o mais antigo à esquerda', (WidgetTester tester) async {
    await pumpHud(
      tester: tester,
      isEmoteMenuOpen: false,
      moods: ['😎', '🐶'],
      statuses: [WorldStatus.mood, WorldStatus.running],
    );
    await tester.pumpAndSettle();
    final Finder mood = find.bySemanticsLabel('${MoodTextsConfig.current}: 😎');
    final Finder running = find.bySemanticsLabel(WorldTextsConfig.runningStatus);
    final Finder dog = find.bySemanticsLabel('${MoodTextsConfig.current}: 🐶');
    expect(tester.getCenter(mood).dx, lessThan(tester.getCenter(dog).dx));
    expect(tester.getCenter(dog).dx, lessThan(tester.getCenter(running).dx));
  });

  testWidgets('o humor é a primeira opção dos emotes e aparece como status', (WidgetTester tester) async {
    final List<String> events = await pumpHud(
      tester: tester,
      isEmoteMenuOpen: true,
      moods: ['😎'],
      statuses: [WorldStatus.mood],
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

  testWidgets('o menu traz só escolher personagem e Configurações', (WidgetTester tester) async {
    final List<String> events = await pumpHud(tester: tester, isEmoteMenuOpen: false);
    await tester.tap(find.bySemanticsLabel(SettingsTextsConfig.open));
    expect(events, ['settings']);
    expect(find.bySemanticsLabel(WorldTextsConfig.backToSelection), findsOneWidget);
  });

  testWidgets('com o card à direita, o minimapa e os menus vão para a esquerda', (WidgetTester tester) async {
    await pumpHud(
      tester: tester,
      isEmoteMenuOpen: false,
      layout: {SettingsConfig.cardSideKey: SettingsHudSide.right.name},
    );
    final double width = tester.getSize(find.byType(Scaffold)).width;
    expect(tester.getCenter(find.byType(WorldPlayerCardWidget)).dx, greaterThan(width / 2));
    expect(tester.getCenter(find.bySemanticsLabel(WorldTextsConfig.minimap)).dx, lessThan(width / 2));
    final Finder menu = find.bySemanticsLabel(WorldTextsConfig.closeMenu);
    final Finder back = find.bySemanticsLabel(WorldTextsConfig.backToSelection);
    expect(tester.getCenter(back).dx, greaterThan(tester.getCenter(menu).dx));
  });

  testWidgets('menus na horizontal ficam lado a lado e abrem para baixo', (WidgetTester tester) async {
    await pumpHud(
      tester: tester,
      isEmoteMenuOpen: true,
      layout: {SettingsConfig.menusAxisKey: SettingsHudAxis.horizontal.name},
    );
    final Finder menu = find.bySemanticsLabel(WorldTextsConfig.closeMenu);
    final Finder emotes = find.bySemanticsLabel(WorldTextsConfig.closeEmotes);
    final Finder wave = find.bySemanticsLabel('${CharacterAnimation.wave.label} (2)');
    final Finder back = find.bySemanticsLabel(WorldTextsConfig.backToSelection);
    expect(tester.getCenter(menu).dy, tester.getCenter(emotes).dy);
    expect(tester.getCenter(emotes).dx, lessThan(tester.getCenter(menu).dx));
    expect(tester.getCenter(back).dy, greaterThan(tester.getCenter(menu).dy));
    expect(tester.getCenter(back).dx, tester.getCenter(menu).dx);
    expect(tester.getCenter(wave).dy, greaterThan(tester.getCenter(emotes).dy));
  });

  testWidgets('status abaixo do minimapa na vertical e minimapa oculto', (WidgetTester tester) async {
    await pumpHud(
      tester: tester,
      isEmoteMenuOpen: false,
      isSystemMenuOpen: false,
      moods: ['😎'],
      statuses: [WorldStatus.mood, WorldStatus.running],
      layout: {
        SettingsConfig.statusAnchorKey: SettingsHudAnchor.minimap.name,
        SettingsConfig.statusAxisKey: SettingsHudAxis.vertical.name,
        SettingsConfig.showMinimapKey: false,
      },
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(WorldTextsConfig.minimap), findsNothing);
    final Finder mood = find.bySemanticsLabel('${MoodTextsConfig.current}: 😎');
    final Finder running = find.bySemanticsLabel(WorldTextsConfig.runningStatus);
    final double width = tester.getSize(find.byType(Scaffold)).width;
    expect(tester.getCenter(mood).dx, greaterThan(width / 2));
    expect(tester.getCenter(mood).dx, tester.getCenter(running).dx);
    expect(tester.getCenter(running).dy, greaterThan(tester.getCenter(mood).dy));
  });

  testWidgets('mostra o contador de FPS quando ligado', (WidgetTester tester) async {
    await pumpHud(tester: tester, isEmoteMenuOpen: false, layout: {SettingsConfig.showFpsKey: true});
    expect(find.text(SettingsTextsConfig.fpsCounter(60)), findsOneWidget);
  });
}
