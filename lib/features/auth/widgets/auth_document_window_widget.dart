import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../configs/auth_texts_config.dart';
import '../models/auth_document_model.dart';

class AuthDocumentWindowWidget extends StatefulWidget {
  final AuthDocument document;

  const AuthDocumentWindowWidget({
    required this.document,
    super.key,
  });

  @override
  State<AuthDocumentWindowWidget> createState() {
    return _AuthDocumentWindowWidgetState();
  }
}

class _AuthDocumentWindowWidgetState extends State<AuthDocumentWindowWidget> {
  late Future<String> _content;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _content = DefaultAssetBundle.of(context).loadString(widget.document.path);
  }

  void _retry() {
    setState(() {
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
    return FutureBuilder<String>(
      future: _content,
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        final bool ready = snapshot.connectionState == ConnectionState.done;
        final String text = snapshot.data?.trim() ?? '';
        final bool available = ready && text.isNotEmpty;
        return ThemeWindowWidget(
          title: widget.document.title,
          closeLabel: AuthTextsConfig.closeDocument,
          onClose: _back,
          tabs: const [],
          bodyHeight: ThemeSizesConfig.windowTallBodyHeight,
          body: Scrollbar(
            child: SingleChildScrollView(
              child: Skeletonizer(
                enabled: !ready,
                child: Text(
                  available ? text : AuthTextsConfig.documentUnavailable,
                  style: ThemeTypographyConfig.body,
                ),
              ),
            ),
          ),
          actions: [
            ThemeButtonWidget(
              label: AuthTextsConfig.back,
              variant: ThemeButtonVariant.neutral,
              enabled: true,
              busy: false,
              onPressed: _back,
            ),
            ThemeButtonWidget(
              label: available ? AuthTextsConfig.agree : AuthTextsConfig.retry,
              variant: ThemeButtonVariant.primary,
              enabled: ready,
              busy: false,
              onPressed: available ? _agree : _retry,
            ),
          ],
        );
      },
    );
  }
}
