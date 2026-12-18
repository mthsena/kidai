import 'package:material_ui/material_ui.dart';

import '../../../core/preload/screens/preload_screen.dart';
import '../../../core/theme/configs/theme_background_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_background_widget.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';
import '../models/auth_document_model.dart';

class AuthDocumentScreen extends StatefulWidget {
  final AuthDocument document;

  const AuthDocumentScreen({required this.document, super.key});

  @override
  State<AuthDocumentScreen> createState() {
    return _AuthDocumentScreenState();
  }
}

class _AuthDocumentScreenState extends State<AuthDocumentScreen> {
  late Future<String> _content;
  int _attempt = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _content = DefaultAssetBundle.of(context).loadString(widget.document.path);
  }

  void _retry() {
    setState(() {
      _attempt++;
      _content = DefaultAssetBundle.of(context).loadString(widget.document.path, cache: false);
    });
  }

  void _agree() {
    Navigator.of(context).pop(true);
  }

  void _back() {
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<String>(
        future: _content,
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          final bool ready = snapshot.connectionState == ConnectionState.done;
          final String text = snapshot.data?.trim() ?? '';
          final bool available = ready && text.isNotEmpty;
          return Stack(
            fit: StackFit.expand,
            children: [
              ThemeBackgroundWidget(
                asset: ThemeBackgroundConfig.login,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: AuthConfig.documentMaxWidth),
                        child: ThemePanelWidget(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: ThemeSizesConfig.spaceLg,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  widget.document.title,
                                  style: ThemeTypographyConfig.title,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                child: Scrollbar(
                                  child: SingleChildScrollView(
                                    child: Text(
                                      available ? text : AuthTextsConfig.documentUnavailable,
                                      style: ThemeTypographyConfig.body,
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                spacing: ThemeSizesConfig.spaceMd,
                                children: [
                                  Expanded(
                                    child: ThemeButtonWidget(
                                      label: AuthTextsConfig.back,
                                      variant: ThemeButtonVariant.neutral,
                                      enabled: true,
                                      busy: false,
                                      onPressed: _back,
                                    ),
                                  ),
                                  Expanded(
                                    child: ThemeButtonWidget(
                                      label: available ? AuthTextsConfig.agree : AuthTextsConfig.retry,
                                      variant: ThemeButtonVariant.primary,
                                      enabled: ready,
                                      busy: false,
                                      onPressed: available ? _agree : _retry,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              PreloadScreen(key: ValueKey<int>(_attempt), ready: ready),
            ],
          );
        },
      ),
    );
  }
}
