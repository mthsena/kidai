import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/vip/configs/vip_texts_config.dart';
import 'package:skooland/features/vip/widgets/vip_offer_window_widget.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    required bool guardianStep,
  }) async {
    final List<String> events = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VipOfferWindowWidget(
            guardianStep: guardianStep,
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
            onClose: () {
              events.add('close');
            },
          ),
        ),
      ),
    );
    return events;
  }

  testWidgets('mostra a oferta com as vantagens, o valor e o botão de assinar', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    final List<String> events = await pump(tester, guardianStep: false);
    await tester.scrollUntilVisible(find.text(VipTextsConfig.price), 100, scrollable: find.byType(Scrollable).last);
    expect(find.text(VipTextsConfig.offerTitle), findsOneWidget);
    for (final String benefit in VipTextsConfig.benefits) {
      expect(find.text(benefit), findsOneWidget);
    }
    expect(find.text(VipTextsConfig.price), findsOneWidget);
    await tester.tap(find.text(VipTextsConfig.subscribe));
    await tester.tap(find.text(VipTextsConfig.close));
    expect(events, ['subscribe', 'close']);
  });

  testWidgets('pede a confirmação do adulto responsável antes de assinar', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    final List<String> events = await pump(tester, guardianStep: true);
    expect(find.text(VipTextsConfig.guardianTitle), findsOneWidget);
    expect(find.text(VipTextsConfig.subscribe), findsNothing);
    await tester.tap(find.text(VipTextsConfig.guardianConfirm));
    await tester.tap(find.text(VipTextsConfig.guardianBack));
    expect(events, ['guardian', 'back']);
  });
}
