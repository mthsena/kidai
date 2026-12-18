import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/vip/configs/vip_texts_config.dart';
import 'package:skooland/features/vip/widgets/vip_offer_panel_widget.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    required bool guardianStep,
  }) async {
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: VipOfferPanelWidget(
              guardianStep: guardianStep,
              message: '',
              busy: false,
              onSubscribe: () {
                events.add('subscribe');
              },
              onGuardianConfirm: () {
                events.add('guardian');
              },
              onGuardianBack: () {
                events.add('back');
              },
            ),
          ),
        ),
      ),
    );
    return events;
  }

  testWidgets('mostra a oferta com as vantagens, o valor e o botão de assinar', (WidgetTester tester) async {
    final List<String> events = await pump(tester, guardianStep: false);
    expect(find.text(VipTextsConfig.offerTitle), findsOneWidget);
    for (final String benefit in VipTextsConfig.benefits) {
      expect(find.text(benefit), findsOneWidget);
    }
    expect(find.text(VipTextsConfig.price), findsOneWidget);
    await tester.tap(find.text(VipTextsConfig.subscribe));
    expect(events, ['subscribe']);
  });

  testWidgets('pede a confirmação do adulto responsável antes de assinar', (WidgetTester tester) async {
    final List<String> events = await pump(tester, guardianStep: true);
    expect(find.text(VipTextsConfig.guardianTitle), findsOneWidget);
    expect(find.text(VipTextsConfig.subscribe), findsNothing);
    await tester.tap(find.text(VipTextsConfig.guardianConfirm));
    await tester.tap(find.text(VipTextsConfig.guardianBack));
    expect(events, ['guardian', 'back']);
  });
}
