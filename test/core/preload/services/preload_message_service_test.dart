import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/preload/configs/preload_config.dart';
import 'package:skooland/core/preload/services/preload_message_service.dart';

void main() {
  testWidgets('alterna as frases no intervalo e volta para a primeira', (WidgetTester tester) async {
    final PreloadMessageService service = PreloadMessageService(messages: const ['A', 'B']);
    service.start();
    expect(service.message.value, 'A');
    await tester.pump(PreloadConfig.messageInterval);
    expect(service.message.value, 'B');
    await tester.pump(PreloadConfig.messageInterval);
    expect(service.message.value, 'A');
    service.dispose();
  });
}
