import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/preload/routes/fade_route.dart';
import 'package:skooland/core/preload/routes/ready_route.dart';
import 'package:skooland/core/theme/configs/theme_sizes_config.dart';

void main() {
  testWidgets('a tela pesada monta escondida sobre a anterior e só aparece quando avisa que está pronta', (
    WidgetTester tester,
  ) async {
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    int previousTaps = 0;
    late VoidCallback markReady;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              previousTaps++;
            },
            child: const Center(child: Text('anterior')),
          ),
        ),
      ),
    );
    final ReadyRoute<void> route = ReadyRoute<void>(
      builder: (VoidCallback onReady) {
        markReady = onReady;
        return const Scaffold(body: Center(child: Text('pesada')));
      },
    );
    bool shown = false;
    navigator.currentState!.push(route);
    unawaited(
      route.shown.then((void value) {
        shown = true;
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('anterior'), findsOneWidget);
    expect(find.text('pesada', skipOffstage: false), findsOneWidget);
    expect(tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity, 0);
    await tester.tapAt(const Offset(10, 10));
    expect(previousTaps, 0);
    expect(shown, isFalse);
    markReady();
    await tester.pumpAndSettle();
    expect(shown, isTrue);
    expect(tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity, 1);
    expect(find.text('anterior'), findsNothing);
    navigator.currentState!.removeRouteBelow(route);
    await tester.pumpAndSettle();
    expect(navigator.currentState!.canPop(), isFalse);
    expect(find.text('pesada'), findsOneWidget);
  });

  testWidgets('a tela leve abre com fade e devolve o resultado', (WidgetTester tester) async {
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(navigatorKey: navigator, home: const Scaffold()));
    final Future<int?> result = navigator.currentState!.push(
      FadeRoute<int>(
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
    await tester.pump(ThemeSizesConfig.motionLong ~/ 2);
    expect(find.byType(FadeTransition), findsWidgets);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(await result, 42);
  });
}
