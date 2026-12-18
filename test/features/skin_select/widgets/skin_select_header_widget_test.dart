import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_icons_config.dart';
import 'package:skooland/features/skin_select/configs/skin_select_texts_config.dart';
import 'package:skooland/features/skin_select/widgets/skin_select_header_widget.dart';

void main() {
  Future<List<String>> pump(WidgetTester tester, {required bool vip}) async {
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SkinSelectHeaderWidget(
            nickname: 'Raposa',
            vip: vip,
            onEditNickname: () {
              events.add('edit');
            },
            onVip: () {
              events.add('vip');
            },
          ),
        ),
      ),
    );
    return events;
  }

  testWidgets('cumprimenta pelo apelido e o botão de editar chama a troca', (WidgetTester tester) async {
    final List<String> events = await pump(tester, vip: false);
    expect(find.text('${SkinSelectTextsConfig.greeting}, Raposa!'), findsOneWidget);
    expect(find.byIcon(ThemeIconsConfig.crown), findsNothing);
    expect(
      tester.getCenter(find.byIcon(ThemeIconsConfig.pencil)).dx,
      lessThan(tester.getCenter(find.text('${SkinSelectTextsConfig.greeting}, Raposa!')).dx),
    );
    expect(find.byIcon(ThemeIconsConfig.logOut), findsNothing);
    await tester.tap(find.byIcon(ThemeIconsConfig.pencil));
    expect(events, ['edit']);
  });

  testWidgets('mostra o selo VIP só para conta VIP', (WidgetTester tester) async {
    final List<String> events = await pump(tester, vip: true);
    await tester.tap(find.byIcon(ThemeIconsConfig.crown));
    expect(events, ['vip']);
  });
}
