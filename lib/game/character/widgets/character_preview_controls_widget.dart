import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/character_texts_config.dart';

class CharacterPreviewControlsWidget extends StatelessWidget {
  final bool isMaleSelected;
  final VoidCallback onSelectMale;
  final VoidCallback onSelectFemale;
  final VoidCallback onBack;

  const CharacterPreviewControlsWidget({
    required this.isMaleSelected,
    required this.onSelectMale,
    required this.onSelectFemale,
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: ThemeIconButtonWidget(
                icon: Icons.arrow_back_rounded,
                semanticLabel: CharacterTextsConfig.back,
                variant: ThemeButtonVariant.neutral,
                onPressed: onBack,
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Wrap(
                spacing: ThemeSizesConfig.spaceMd,
                children: [
                  ThemeButtonWidget(
                    label: CharacterTextsConfig.male,
                    icon: Icons.face_rounded,
                    variant: isMaleSelected ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                    enabled: true,
                    onPressed: onSelectMale,
                  ),
                  ThemeButtonWidget(
                    label: CharacterTextsConfig.female,
                    icon: Icons.face_3_rounded,
                    variant: isMaleSelected ? ThemeButtonVariant.neutral : ThemeButtonVariant.secondary,
                    enabled: true,
                    onPressed: onSelectFemale,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
