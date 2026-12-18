import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_typography_config.dart';
import 'package:skooland/game/world/widgets/world_clock_widget.dart';

void main() {
  testWidgets('mostra o horário atual em HH:mm com sombra', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: WorldClockWidget())));
    final Text text = tester.widget<Text>(find.byType(Text));
    expect(RegExp(r'^\d{2}:\d{2}$').hasMatch(text.data ?? ''), isTrue);
    expect(text.style, ThemeTypographyConfig.clock);
    expect(text.style?.shadows, isNotEmpty);
  });
}
