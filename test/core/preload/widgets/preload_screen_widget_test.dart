import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:skooland/core/preload/configs/preload_config.dart';
import 'package:skooland/core/preload/configs/preload_texts_config.dart';
import 'package:skooland/core/preload/models/preload_progress_model.dart';
import 'package:skooland/core/preload/widgets/preload_screen_widget.dart';

void main() {
  testWidgets('mostra só a barra, a frase e a versão, com título e passo para leitores de tela', (
    WidgetTester tester,
  ) async {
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
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('SkooLand'), findsNothing);
    expect(find.text('42%'), findsNothing);
    expect(find.text('Carregando personagens'), findsNothing);
    expect(find.bySemanticsLabel('SkooLand. Carregando personagens'), findsOneWidget);
    expect(find.text('Aqui você aprende enquanto joga.'), findsOneWidget);
    final Rect version = tester.getRect(find.text('1.0.0'));
    expect(version.right, greaterThan(700));
    expect(version.bottom, greaterThan(550));
    expect(tester.getSemantics(find.bySemanticsLabel('SkooLand. Carregando personagens')).value, '42%');
  });

  testWidgets('mantém a barra cheia e no lugar durante os saltos de progresso e a troca de frase', (tester) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    Rect? initial;
    for (final double progress in [0.0, 0.42, 1.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PreloadScreenWidget(
              title: 'SkooLand',
              progress: PreloadProgressModel(value: progress, step: 'Preparando'),
              message: PreloadTextsConfig.messages[progress == 0 ? 0 : 1],
              version: '1.0.0',
            ),
          ),
        ),
      );
      await tester.pump(PreloadConfig.messageFade);
      final Finder shine = find.bySubtype<Skeletonizer>();
      final Rect bar = tester.getRect(shine);
      initial ??= bar;
      expect(bar, initial);
      expect(bar.size, const Size(PreloadConfig.barWidth, PreloadConfig.barHeight));
      expect(tester.widget<Skeletonizer>(shine).enabled, progress < 1);
    }
  });

  testWidgets('respeita movimento reduzido durante o carregamento', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: PreloadScreenWidget(
            title: 'SkooLand',
            progress: PreloadProgressModel(value: 0.2, step: 'Preparando'),
            message: 'Preparando',
            version: '',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Skeletonizer>(find.bySubtype<Skeletonizer>()).enabled, isFalse);
  });

  test('considera completo só ao chegar em 100%', () {
    expect(const PreloadProgressModel(value: 0.99, step: '').isComplete, isFalse);
    expect(const PreloadProgressModel(value: 1, step: '').isComplete, isTrue);
  });
}
