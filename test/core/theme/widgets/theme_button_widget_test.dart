import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/models/theme_button_variant_model.dart';
import 'package:skooland/core/theme/widgets/theme_button_widget.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester, {
    required bool enabled,
    required VoidCallback onPressed,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ThemeButtonWidget(
              label: 'Jogar',
              variant: ThemeButtonVariant.primary,
              enabled: enabled,
              busy: false,
              onPressed: onPressed,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('chama a ação ao tocar no botão habilitado', (WidgetTester tester) async {
    int presses = 0;
    await pumpButton(
      tester,
      enabled: true,
      onPressed: () {
        presses++;
      },
    );
    await tester.tap(find.text('Jogar'));
    expect(presses, 1);
  });

  testWidgets('ignora toques no botão desabilitado', (WidgetTester tester) async {
    int presses = 0;
    await pumpButton(
      tester,
      enabled: false,
      onPressed: () {
        presses++;
      },
    );
    await tester.tap(find.text('Jogar'), warnIfMissed: false);
    expect(presses, 0);
  });

  testWidgets('expõe o rótulo para leitores de tela', (WidgetTester tester) async {
    await pumpButton(tester, enabled: true, onPressed: () {});
    expect(find.bySemanticsLabel('Jogar'), findsOneWidget);
  });
}
