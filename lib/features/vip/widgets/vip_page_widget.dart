import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_background_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_background_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/vip_texts_config.dart';

class VipPageWidget extends StatelessWidget {
  final VoidCallback onBack;
  final Widget child;

  const VipPageWidget({
    required this.onBack,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemeBackgroundWidget(
        asset: ThemeBackgroundConfig.login,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: ThemeSizesConfig.panelMaxWidth),
                      child: child,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: ThemeIconButtonWidget(
                    icon: ThemeIconsConfig.arrowLeft,
                    semanticLabel: VipTextsConfig.back,
                    variant: ThemeButtonVariant.neutral,
                    onPressed: onBack,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
