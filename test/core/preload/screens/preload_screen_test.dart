import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/injection/configs/injection_config.dart';
import 'package:skooland/core/preload/configs/preload_config.dart';
import 'package:skooland/core/preload/configs/preload_texts_config.dart';
import 'package:skooland/core/preload/routes/preload_route.dart';
import 'package:skooland/core/preload/screens/preload_screen.dart';
import 'package:skooland/core/preload/widgets/preload_screen_widget.dart';

void main() {
  setUpAll(loadInjections);

  testWidgets('troca frases durante a espera e só muda o cenário na próxima visita', (WidgetTester tester) async {
    Future<void> show({required int visit, required bool ready}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PreloadScreen(key: ValueKey<int>(visit), ready: ready),
        ),
      );
    }

    PreloadScreenWidget current() {
      return tester.widget<PreloadScreenWidget>(find.byType(PreloadScreenWidget));
    }

    await show(visit: 0, ready: false);
    final int first = PreloadConfig.backgrounds.indexOf(current().background);
    expect(first, isNonNegative);
    final String message = current().message;
    await tester.pump(PreloadConfig.messageInterval);
    expect(current().message, isNot(message));
    expect(current().background, PreloadConfig.backgrounds[first]);
    await show(visit: 0, ready: false);
    expect(current().background, PreloadConfig.backgrounds[first]);
    await show(visit: 0, ready: true);
    await tester.pumpAndSettle();
    expect(find.byType(PreloadScreenWidget), findsNothing);
    for (int visit = 1; visit <= PreloadConfig.backgrounds.length; visit++) {
      await show(visit: visit, ready: true);
      expect(current().background, PreloadConfig.backgrounds[(first + visit) % PreloadConfig.backgrounds.length]);
      expect(PreloadTextsConfig.messages, contains(current().message));
      await tester.pump(PreloadConfig.barShine);
      await tester.pumpAndSettle();
      expect(find.byType(PreloadScreenWidget), findsNothing);
    }
  });

  testWidgets('uma rota simples bloqueia o toque até o fim do preload e devolve o resultado', (
    WidgetTester tester,
  ) async {
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(navigatorKey: navigator, home: const Scaffold()));
    final Future<int?> result = navigator.currentState!.push(
      PreloadRoute<int>(
        screen: Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              navigator.currentState!.pop(42);
            },
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tapAt(const Offset(100, 100));
    await tester.pump();
    expect(find.byType(PreloadScreenWidget), findsOneWidget);
    await tester.pump(PreloadConfig.barShine);
    await tester.pumpAndSettle();
    expect(find.byType(PreloadScreenWidget), findsNothing);
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(navigator.currentState!.canPop(), isFalse);
    expect(await result, 42);
  });

  testWidgets('com movimento reduzido espera apenas a preparação da tela', (WidgetTester tester) async {
    for (final bool ready in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PreloadScreen(ready: ready),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(PreloadScreenWidget), ready ? findsNothing : findsOneWidget);
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(data: MediaQueryData(), child: PreloadScreen(ready: true)),
      ),
    );
    expect(find.byType(PreloadScreenWidget), findsNothing);
  });
}
