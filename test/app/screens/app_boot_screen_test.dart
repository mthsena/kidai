import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skooland/app/injections/app_injection.dart';
import 'package:skooland/app/screens/app_boot_screen.dart';
import 'package:skooland/app/widgets/app_splash_widget.dart';
import 'package:skooland/features/auth/screens/auth_login_screen.dart';

void main() {
  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'SkooLand',
      packageName: 'skooland',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    loadAppInjections();
  });

  testWidgets('abre o splash e depois o login, sem carregar os modelos antes', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppBootScreen()));
    expect(tester.takeException(), isNull);
    expect(find.byType(AppSplashWidget), findsOneWidget);
    await tester.runAsync(() {
      return Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(find.byType(AuthLoginScreen), findsOneWidget);
  });
}
