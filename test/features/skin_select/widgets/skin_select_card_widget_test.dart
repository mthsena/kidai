import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_icons_config.dart';
import 'package:skooland/features/skin_select/widgets/skin_select_card_widget.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool locked}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 180,
              child: SkinSelectCardWidget(skin: CharacterSkin.boy01, selected: false, locked: locked, onTap: () {}),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('skin VIP sem VIP mostra cadeado e avisa o leitor de tela', (WidgetTester tester) async {
    await pump(tester, locked: true);
    expect(find.byIcon(ThemeIconsConfig.lock), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('VIP, bloqueada')), findsOneWidget);
  });

  testWidgets('skin liberada não mostra cadeado', (WidgetTester tester) async {
    await pump(tester, locked: false);
    expect(find.byIcon(ThemeIconsConfig.lock), findsNothing);
  });
}
