import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/skin_select/configs/skin_select_texts_config.dart';
import 'package:skooland/features/skin_select/widgets/skin_select_list_widget.dart';
import 'package:skooland/game/character/models/character_sex_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

void main() {
  Future<List<String>> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final List<CharacterSkin> skins = CharacterSkin.ofSex(sex: CharacterSex.boy);
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SkinSelectListWidget(
            skins: skins,
            selectedSkin: skins.first,
            lockedSkins: const [],
            onChoose: (CharacterSkin skin) {
              events.add(skin.skinId);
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

  testWidgets('marca uma skin grátis do sexo e escolhe', (WidgetTester tester) async {
    final List<String> events = await pump(tester);
    final List<CharacterSkin> skins = CharacterSkin.ofSex(sex: CharacterSex.boy);
    expect(find.text(SkinSelectTextsConfig.list), findsOneWidget);
    expect(find.bySemanticsLabel('${skins.first.label}, ${SkinSelectTextsConfig.selected}'), findsOneWidget);
    expect(find.text(CharacterSkin.girl02.label), findsNothing);
    await tester.tap(find.bySemanticsLabel(skins[1].label));
    await tester.pump();
    expect(events, isEmpty);
    await tester.tap(find.bySemanticsLabel(SkinSelectTextsConfig.choose));
    expect(events, [skins[1].skinId]);
  });

  testWidgets('a aba VIP sem skins mostra o aviso, e Voltar ou tocar fora fecham', (WidgetTester tester) async {
    final List<String> events = await pump(tester);
    await tester.tap(find.bySemanticsLabel(SkinSelectTextsConfig.vipTab));
    await tester.pumpAndSettle();
    expect(find.text(SkinSelectTextsConfig.empty), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(SkinSelectTextsConfig.close));
    await tester.tapAt(const Offset(10, 10));
    expect(events, ['close', 'close']);
  });
}
