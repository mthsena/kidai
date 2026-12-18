import '../configs/auth_texts_config.dart';

enum AuthDocument {
  terms(AuthTextsConfig.terms, 'assets/documents/terms.txt'),
  privacy(AuthTextsConfig.privacy, 'assets/documents/privacy.txt');

  final String title;
  final String path;

  const AuthDocument(this.title, this.path);
}
