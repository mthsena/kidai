import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/message/configs/message_texts_config.dart';
import 'package:skooland/core/message/services/message_service.dart';
import 'package:skooland/core/message/widgets/message_host_widget.dart';

void main() {
  Future<MessageService> pump(WidgetTester tester) async {
    final MessageService service = MessageService();
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() {
      service.clear();
      return tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            const Scaffold(body: SizedBox.expand()),
            MessageHostWidget(service: service),
          ],
        ),
      ),
    );
    return service;
  }

  testWidgets('mostra no topo e o X tira da tela', (WidgetTester tester) async {
    final MessageService service = await pump(tester);
    service.success(text: 'Apelido trocado.');
    await tester.pumpAndSettle();
    expect(find.text('Apelido trocado.'), findsOneWidget);
    expect(tester.getCenter(find.text('Apelido trocado.')).dy, lessThan(100));
    await tester.tap(find.bySemanticsLabel(MessageTextsConfig.close));
    await tester.pumpAndSettle();
    expect(find.text('Apelido trocado.'), findsNothing);
    expect(service.messages.value, isEmpty);
  });

  testWidgets('arrastar para cima tira da tela', (WidgetTester tester) async {
    final MessageService service = await pump(tester);
    service.error(text: 'Senha incorreta.');
    await tester.pumpAndSettle();
    await tester.fling(find.text('Senha incorreta.'), const Offset(0, -200), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Senha incorreta.'), findsNothing);
    expect(service.messages.value, isEmpty);
  });

  testWidgets('some sozinha depois do tempo', (WidgetTester tester) async {
    final MessageService service = await pump(tester);
    service.celebrate(text: 'Parabéns! Você chegou ao nível 2.');
    await tester.pumpAndSettle();
    expect(find.text('Parabéns! Você chegou ao nível 2.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Parabéns! Você chegou ao nível 2.'), findsNothing);
  });
}
