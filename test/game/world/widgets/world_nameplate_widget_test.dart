import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_colors_config.dart';
import 'package:skooland/game/world/models/world_nameplate_model.dart';
import 'package:skooland/game/world/widgets/world_nameplate_widget.dart';

void main() {
  Future<void> pump(WidgetTester tester, WorldNameplateModel nameplate, {String mood = ''}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorldNameplateWidget(nickname: 'Raposa_Azul', mood: mood, nameplate: nameplate),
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
    expect(rect.bottom, closeTo(300, 1));
  });

  testWidgets('some quando o ponto sai da tela', (WidgetTester tester) async {
    await pump(tester, WorldNameplateModel.hidden());
    expect(find.text('Raposa_Azul'), findsNothing);
  });

  testWidgets('o humor fica no fim do apelido', (WidgetTester tester) async {
    await pump(tester, const WorldNameplateModel(x: 0.5, y: 0.5, visible: true), mood: '😎');
    expect(find.text('Raposa_Azul 😎'), findsOneWidget);
  });
}
