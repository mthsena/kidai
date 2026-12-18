import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/app/widgets/app_splash_widget.dart';
import 'package:skooland/core/theme/configs/theme_background_config.dart';
import 'package:skooland/core/theme/configs/theme_colors_config.dart';

void main() {
  testWidgets('mostra a mesma arte do splash nativo sobre fundo preto', (WidgetTester tester) async {
    await tester.pumpWidget(const AppSplashWidget());

    final Image image = tester.widget<Image>(find.byType(Image));
    final AssetImage asset = image.image as AssetImage;
    expect(asset.assetName, ThemeBackgroundConfig.splash);
    expect(image.fit, BoxFit.contain);
    final ColoredBox box = tester.widget<ColoredBox>(find.byType(ColoredBox));
    expect(box.color, ThemeColorsConfig.splash);
  });
}
