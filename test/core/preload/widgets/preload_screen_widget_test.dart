import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/preload/models/preload_progress_model.dart';
import 'package:skooland/core/preload/widgets/preload_screen_widget.dart';

void main() {
  testWidgets('mostra título, porcentagem, passo atual, frase e versão', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PreloadScreenWidget(
          title: 'SkooLand',
          progress: PreloadProgressModel(value: 0.42, step: 'Carregando personagens'),
          message: 'Aqui você aprende enquanto joga.',
          version: '1.0.0',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('SkooLand'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
    expect(find.text('Carregando personagens'), findsOneWidget);
    expect(find.text('Aqui você aprende enquanto joga.'), findsOneWidget);
    final Rect version = tester.getRect(find.text('1.0.0'));
    expect(version.right, greaterThan(700));
    expect(version.bottom, greaterThan(550));
    final FractionallySizedBox fill = tester.widget(find.byType(FractionallySizedBox));
    expect(fill.widthFactor, closeTo(0.42, 0.001));
  });

  test('considera completo só ao chegar em 100%', () {
    expect(const PreloadProgressModel(value: 0.99, step: '').isComplete, isFalse);
    expect(const PreloadProgressModel(value: 1, step: '').isComplete, isTrue);
  });
}
