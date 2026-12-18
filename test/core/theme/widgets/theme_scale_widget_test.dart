import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/theme/configs/theme_scale_config.dart';
import 'package:skooland/core/theme/widgets/theme_scale_widget.dart';

void main() {
  test('escala pela altura da tela, com a base de 500 e limites', () {
    expect(ThemeScaleConfig.scaleOf(size: const Size(1000, 500)), 1);
    expect(ThemeScaleConfig.scaleOf(size: const Size(667, 375)), closeTo(0.75, 0.001));
    expect(ThemeScaleConfig.scaleOf(size: const Size(500, 250)), ThemeScaleConfig.minScale);
    expect(ThemeScaleConfig.scaleOf(size: const Size(1280, 720)), ThemeScaleConfig.maxScale);
  });

  testWidgets('desenha na base e ocupa a tela inteira, com o 3D na resolução física', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1688, 780);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    late MediaQueryData inner;
    final GlobalKey box = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) {
          return ThemeScaleWidget(child: child ?? const SizedBox.shrink());
        },
        home: Builder(
          builder: (BuildContext context) {
            inner = MediaQuery.of(context);
            return SizedBox.expand(key: box);
          },
        ),
      ),
    );
    expect(inner.size.height, closeTo(500, 0.01));
    expect(inner.size.width * inner.devicePixelRatio, closeTo(1688, 0.01));
    expect(tester.getSize(find.byKey(box)).height, closeTo(500, 0.01));
    expect(tester.getBottomRight(find.byKey(box)).dx, closeTo(844, 0.01));
    expect(tester.getBottomRight(find.byKey(box)).dy, closeTo(390, 0.01));
  });
}
