import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/message/configs/message_config.dart';
import 'package:skooland/core/message/models/message_kind_model.dart';
import 'package:skooland/core/message/models/message_model.dart';
import 'package:skooland/core/message/services/message_service.dart';

List<String> _texts(MessageService service) {
  return service.messages.value.map((MessageModel message) {
    return message.text;
  }).toList();
}

void main() {
  testWidgets('a mais nova fica em cima e só ficam 3', (WidgetTester tester) async {
    final MessageService service = MessageService();
    service.info(text: 'um');
    service.success(text: 'dois');
    service.error(text: 'três');
    service.celebrate(text: 'quatro');
    expect(_texts(service), ['quatro', 'três', 'dois']);
    expect(service.messages.value.first.kind, MessageKind.celebration);
    service.clear();
  });

  testWidgets('a mesma mensagem não duplica e reinicia o tempo', (WidgetTester tester) async {
    final MessageService service = MessageService();
    final int first = service.info(text: 'oi');
    await tester.pump(const Duration(seconds: 3));
    final int again = service.info(text: 'oi');
    expect(again, first);
    expect(_texts(service), ['oi']);
    await tester.pump(const Duration(seconds: 3));
    expect(_texts(service), ['oi']);
    await tester.pump(const Duration(seconds: 2));
    expect(_texts(service), isEmpty);
  });

  testWidgets('informação some em 4 segundos e erro em 6', (WidgetTester tester) async {
    final MessageService service = MessageService();
    service.info(text: 'info');
    service.error(text: 'erro');
    await tester.pump(MessageConfig.shortDuration);
    expect(_texts(service), ['erro']);
    await tester.pump(MessageConfig.longDuration - MessageConfig.shortDuration);
    expect(_texts(service), isEmpty);
  });

  testWidgets('texto vazio não aparece e dispensar tira na hora', (WidgetTester tester) async {
    final MessageService service = MessageService();
    expect(service.error(text: ''), MessageConfig.noMessage);
    final int id = service.error(text: 'falhou');
    service.dismiss(id: id);
    service.dismiss(id: MessageConfig.noMessage);
    expect(_texts(service), isEmpty);
  });
}
