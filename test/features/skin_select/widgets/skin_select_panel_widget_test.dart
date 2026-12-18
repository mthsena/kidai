import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/skin_select/configs/skin_select_texts_config.dart';
import 'package:skooland/features/skin_select/widgets/skin_select_panel_widget.dart';
import 'package:skooland/game/character/models/character_sex_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

void main() {
  testWidgets('mostra as skins do sexo, troca a escolha e entra', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final List<CharacterSkin> skins = CharacterSkin.ofSex(sex: CharacterSex.boy);
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 700,
              child: SkinSelectPanelWidget(
                skins: skins,
                selectedSkin: skins.first,
                lockedSkins: const [],
                message: '',
                busy: false,
                onSelect: (CharacterSkin skin) {
                  events.add(skin.skinId);
                },
                onEnter: () {
                  events.add('enter');
                },
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text(SkinSelectTextsConfig.title), findsOneWidget);
    expect(find.text(skins[1].label), findsOneWidget);
    expect(find.bySemanticsLabel('${skins.first.label}, ${SkinSelectTextsConfig.selected}'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(skins[1].label));
    await tester.tap(find.bySemanticsLabel(SkinSelectTextsConfig.enter));
    expect(events, [skins[1].skinId, 'enter']);
    expect(find.text(CharacterSkin.girl02.label), findsNothing);
  });
}
