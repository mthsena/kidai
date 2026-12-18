import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_colors_config.dart';
import 'package:skooland/game/mood/configs/mood_config.dart';
import 'package:skooland/game/world/configs/world_hud_config.dart';
import 'package:skooland/game/world/models/world_nameplate_model.dart';
import 'package:skooland/game/world/widgets/world_nameplate_widget.dart';

void main() {
  Future<void> pump(WidgetTester tester, WorldNameplateModel nameplate, {List<String> moods = const []}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorldNameplateWidget(nickname: 'Raposa_Azul', moods: moods, nameplate: nameplate),
        ),
      ),
    );
  }

  testWidgets('mostra o nickname em branco com sombra preta, centrado acima do ponto', (WidgetTester tester) async {
    await pump(tester, const WorldNameplateModel(x: 0.5, y: 0.5, visible: true));
    final Text text = tester.widget<Text>(find.text('Raposa_Azul'));
    expect(text.style?.color, ThemeColorsConfig.white);
    expect(text.style?.shadows?.first.color, ThemeColorsConfig.nameplateShadow);
    final Rect rect = tester.getRect(find.text('Raposa_Azul'));
    expect(rect.center.dx, closeTo(400, 1));
    expect(rect.bottom, closeTo(300 - WorldHudConfig.nameplateGap, 1));
  });

  testWidgets('some quando o ponto sai da tela', (WidgetTester tester) async {
    await pump(tester, WorldNameplateModel.hidden());
    expect(find.text('Raposa_Azul'), findsNothing);
  });

  testWidgets('o humor fica centrado acima do apelido, com a mesma margem da cabeça', (WidgetTester tester) async {
    await pump(tester, const WorldNameplateModel(x: 0.5, y: 0.5, visible: true), moods: ['😎', '🐶']);
    final Rect mood = tester.getRect(find.text('😎 🐶'));
    final Rect nickname = tester.getRect(find.text('Raposa_Azul'));
    expect(nickname.top - mood.bottom, closeTo(WorldHudConfig.nameplateGap, 0.5));
    expect(mood.center.dx, closeTo(nickname.center.dx, 1));
    expect(tester.widget<Text>(find.text('😎 🐶')).style?.fontSize, MoodConfig.nameplateEmojiSize);
  });
}
