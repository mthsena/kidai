import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_icons_config.dart';
import 'package:skooland/game/world/services/world_exit_service.dart';
import 'package:skooland/game/world/widgets/world_exit_confirmation_widget.dart';
import 'package:skooland/game/world/widgets/world_exit_widget.dart';

void main() {
  testWidgets('mostra de 10 a 01 e sai uma vez após dez segundos, mesmo com outro toque', (WidgetTester tester) async {
    final WorldExitService exit = WorldExitService();
    addTearDown(exit.dispose);
    int calls = 0;
    void finish() {
      calls++;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<int>(
            valueListenable: exit.remaining,
            builder: (BuildContext context, int seconds, Widget? child) {
              return WorldExitWidget(seconds: seconds, onCancel: exit.cancel);
            },
          ),
        ),
      ),
    );
    expect(find.textContaining('Saindo em'), findsNothing);
    exit.start(onComplete: finish);
    await tester.pump();
    expect(find.text('Saindo em 10...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Saindo em 09...'), findsOneWidget);
    exit.start(onComplete: finish);
    await tester.pump(const Duration(milliseconds: 8999));
    expect(find.text('Saindo em 01...'), findsOneWidget);
    expect(calls, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(calls, 1);
    expect(find.textContaining('Saindo em'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    expect(calls, 1);
  });

  testWidgets('Não mantém o mapa, Sim permite iniciar e o X cancela sem impedir outra saída', (
    WidgetTester tester,
  ) async {
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    final WorldExitService exit = WorldExitService();
    addTearDown(exit.dispose);
    int calls = 0;
    void finish() {
      calls++;
    }

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Scaffold(
          body: ValueListenableBuilder<int>(
            valueListenable: exit.remaining,
            builder: (BuildContext context, int seconds, Widget? child) {
              return WorldExitWidget(seconds: seconds, onCancel: exit.cancel);
            },
          ),
        ),
      ),
    );
    for (final String answer in ['Não', 'Sim']) {
      final Future<bool?> result = showDialog<bool>(
        context: navigator.currentState!.overlay!.context,
        builder: (BuildContext context) {
          return const WorldExitConfirmationWidget();
        },
      );
      await tester.pumpAndSettle();
      expect(find.text('Deseja mesmo sair?'), findsOneWidget);
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
      expect(await result, answer == 'Sim');
    }
    exit.start(onComplete: finish);
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Saindo em 03...'), findsOneWidget);
    await tester.tap(find.byIcon(ThemeIconsConfig.x));
    await tester.pump();
    expect(find.textContaining('Saindo em'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    expect(calls, 0);
    exit.start(onComplete: finish);
    await tester.pump(const Duration(seconds: 10));
    expect(calls, 1);
  });

  testWidgets('fechar a cena antes do fim cancela a saída agendada', (WidgetTester tester) async {
    final WorldExitService exit = WorldExitService();
    exit.start(
      onComplete: () {
        fail('A cena já foi fechada');
      },
    );
    await tester.pump(const Duration(seconds: 3));
    exit.dispose();
    await tester.pump(const Duration(seconds: 10));
  });
}
