import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';

class SkinSelectArrowWidget extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final bool visible;
  final VoidCallback onPressed;

  const SkinSelectArrowWidget({
    required this.icon,
    required this.semanticLabel,
    required this.visible,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: reduced ? Duration.zero : ThemeSizesConfig.motionMedium,
          child: ThemeIconButtonWidget(
            icon: icon,
            semanticLabel: semanticLabel,
            variant: ThemeButtonVariant.neutral,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}
