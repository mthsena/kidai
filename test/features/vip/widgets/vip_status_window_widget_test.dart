import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/features/vip/configs/vip_texts_config.dart';
import 'package:skooland/features/vip/widgets/vip_status_window_widget.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    required bool renews,
    required int daysLeft,
  }) async {
    final List<String> events = [];
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VipStatusWindowWidget(
            renews: renews,
            daysLeft: daysLeft,
            untilText: '28/02/2026',
            busy: false,
            onCancel: () {
              events.add('cancel');
            },
            onRenew: () {
              events.add('renew');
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

  testWidgets('VIP com renovação mostra os dias para renovar, a data e permite cancelar', (WidgetTester tester) async {
    final List<String> events = await pump(tester, renews: true, daysLeft: 12);
    expect(find.text('${VipTextsConfig.renewsIn} 12 ${VipTextsConfig.days}'), findsOneWidget);
    expect(find.text('${VipTextsConfig.renewsOn} 28/02/2026.'), findsOneWidget);
    expect(find.text(VipTextsConfig.price), findsOneWidget);
    await tester.tap(find.text(VipTextsConfig.cancel));
    expect(events, ['cancel']);
  });

  testWidgets('VIP cancelado mostra quando termina e permite voltar a renovar', (WidgetTester tester) async {
    final List<String> events = await pump(tester, renews: false, daysLeft: 1);
    expect(find.text('${VipTextsConfig.endsIn} 1 ${VipTextsConfig.day}'), findsOneWidget);
    expect(find.text(VipTextsConfig.canceledNote), findsOneWidget);
    await tester.tap(find.text(VipTextsConfig.renew));
    expect(events, ['renew']);
  });
}
