import 'package:flutter_test/flutter_test.dart';
import 'package:kidai/core/preload/models/preload_progress_model.dart';
import 'package:kidai/core/preload/widgets/preload_screen_widget.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('mostra título, porcentagem e passo atual', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PreloadScreenWidget(
          title: 'KidAI',
          progress: PreloadProgressModel(value: 0.42, step: 'Carregando personagens'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('KidAI'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
    expect(find.text('Carregando personagens'), findsOneWidget);
    final FractionallySizedBox fill = tester.widget(find.byType(FractionallySizedBox));
    expect(fill.widthFactor, closeTo(0.42, 0.001));
  });

  test('considera completo só ao chegar em 100%', () {
    expect(const PreloadProgressModel(value: 0.99, step: '').isComplete, isFalse);
    expect(const PreloadProgressModel(value: 1, step: '').isComplete, isTrue);
  });
}
