import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skooland/core/injection/configs/injection_config.dart';
import 'package:skooland/core/theme/widgets/theme_button_widget.dart';
import 'package:skooland/features/auth/configs/auth_texts_config.dart';
import 'package:skooland/features/auth/injections/auth_injection.dart';
import 'package:skooland/features/auth/models/auth_document_model.dart';
import 'package:skooland/features/auth/screens/auth_login_screen.dart';
import 'package:skooland/features/auth/widgets/auth_document_window_widget.dart';
import 'package:skooland/features/auth/widgets/auth_sign_up_form_widget.dart';

class DocumentBundle extends CachingAssetBundle {
  final Map<String, String> documents = {};

  @override
  Future<ByteData> load(String key) {
    return rootBundle.load(key);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return documents[key]!;
  }
}

class RetryBundle extends DocumentBundle {
  int attempts = 0;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    attempts++;
    if (attempts == 1) {
      throw StateError('falha de leitura');
    }
    return 'Documento recuperado';
  }
}

void main() {
  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
    loadInjections();
    loadAuthInjections();
  });

  testWidgets('uma caixa aceita os dois documentos, os links abrem a leitura e o formulário mantém os dados', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() {
      return tester.binding.setSurfaceSize(null);
    });
    final DocumentBundle bundle = DocumentBundle();
    await tester.runAsync(() async {
      for (final AuthDocument document in AuthDocument.values) {
        final String text = await rootBundle.loadString(document.path);
        bundle.documents[document.path] = text;
        expect(text, contains('Texto provisório para demonstração'));
      }
    });
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: bundle,
        child: const MaterialApp(home: AuthLoginScreen()),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    bool enabled() {
      final Finder submit = find
          .descendant(of: find.byType(AuthSignUpFormWidget), matching: find.byType(ThemeButtonWidget))
          .last;
      return tester.widget<ThemeButtonWidget>(submit).enabled;
    }

    await tap(find.text(AuthTextsConfig.signUpTab));
    await tester.enterText(find.byType(TextField).first, 'Raposa');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(enabled(), isFalse);
    expect(find.byType(Checkbox), findsOneWidget);
    await tap(find.text(AuthTextsConfig.termsLink));
    expect(find.textContaining('O SkooLand é um jogo'), findsOneWidget);
    await tap(find.text(AuthTextsConfig.back));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tap(find.text(AuthTextsConfig.privacyLink));
    expect(find.textContaining('O cadastro de teste pede'), findsOneWidget);
    await tap(find.text(AuthTextsConfig.agree));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(enabled(), isFalse);
    await tap(find.byType(Checkbox));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(enabled(), isTrue);
    expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, 'Raposa');
    await tap(find.byType(Checkbox));
    expect(enabled(), isFalse);
  });

  testWidgets('sem conteúdo oferece nova tentativa e não permite aceitar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: RetryBundle(),
          child: const AuthDocumentWindowWidget(document: AuthDocument.terms),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AuthTextsConfig.documentUnavailable), findsOneWidget);
    expect(find.text(AuthTextsConfig.agree), findsNothing);
    await tester.tap(find.text(AuthTextsConfig.retry));
    await tester.pumpAndSettle();
    expect(find.text('Documento recuperado'), findsOneWidget);
    expect(find.text(AuthTextsConfig.agree), findsOneWidget);
  });
}
